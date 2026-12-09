using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc;
using MongoDB.Bson;
using MongoDB.Bson.IO;
using MongoDB.Driver;
using PhongTroAPI.DataAccess;
using PhongTroAPI.SeedData;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.Json;
using System.Text.RegularExpressions;
using System.Threading.Tasks;

namespace PhongTroAPI.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    [Authorize(Roles = "Admin,NguoiQuanLy")]
    public class BackupController : ControllerBase
    {
        private readonly IMongoDatabase _db;
        private readonly IWebHostEnvironment _env;
        private readonly ElasticSeeder _elasticSeeder;

        private static readonly Regex SafeFileNameRegex = new(
            @"^[a-zA-Z0-9_\-\.]+\.json$",
            RegexOptions.Compiled
        );

        public BackupController(
            MongoDbContext mongoContext,
            IWebHostEnvironment env,
            ElasticSeeder elasticSeeder)
        {
            _db = mongoContext.Database;
            _env = env;
            _elasticSeeder = elasticSeeder;
        }

        private string GetBackupDirectory()
        {
            var dir = Path.Combine(_env.ContentRootPath, "backups");
            Directory.CreateDirectory(dir);
            return dir;
        }

        private static bool IsValidBackupFileName(string? fileName)
        {
            if (string.IsNullOrWhiteSpace(fileName)) return false;
            if (fileName.Contains("..")) return false;
            if (Path.GetFileName(fileName) != fileName) return false;
            return SafeFileNameRegex.IsMatch(fileName);
        }

        private async Task<List<CollectionStatDto>> GetLiveCollectionStatsAsync()
        {
            var cursor = await _db.ListCollectionNamesAsync();
            var names = await cursor.ToListAsync();

            var stats = new List<CollectionStatDto>();
            foreach (var name in names.Where(n => !n.StartsWith("system.", StringComparison.OrdinalIgnoreCase)).OrderBy(n => n))
            {
                var col = _db.GetCollection<BsonDocument>(name);
                var count = await col.CountDocumentsAsync(FilterDefinition<BsonDocument>.Empty);
                stats.Add(new CollectionStatDto
                {
                    Name = name,
                    Count = count
                });
            }

            return stats;
        }

        [HttpGet("list")]
        public async Task<IActionResult> GetOverview()
        {
            var stats = await GetLiveCollectionStatsAsync();
            var dir = GetBackupDirectory();
            var files = Directory.GetFiles(dir, "*.json")
                .Select(path => new FileInfo(path))
                .OrderByDescending(fi => fi.CreationTimeUtc)
                .ThenByDescending(fi => fi.Name)
                .ToList();

            var backups = new List<BackupMetadataDto>();
            foreach (var fi in files)
            {
                try
                {
                    var content = await System.IO.File.ReadAllTextAsync(fi.FullName);
                    using var doc = JsonDocument.Parse(content);
                    var root = doc.RootElement;

                    var createdAt = root.TryGetProperty("createdAt", out var createdProp)
                        ? createdProp.GetString() ?? fi.CreationTimeUtc.ToString("O")
                        : fi.CreationTimeUtc.ToString("O");

                    var collectionsCount = root.TryGetProperty("collectionsCount", out var colCountProp)
                        ? colCountProp.GetInt32()
                        : 0;

                    var totalDocs = root.TryGetProperty("totalDocuments", out var docsCountProp)
                        ? docsCountProp.GetInt64()
                        : 0;

                    backups.Add(new BackupMetadataDto
                    {
                        FileName = fi.Name,
                        CreatedAt = createdAt,
                        SizeKb = Math.Round(fi.Length / 1024.0, 1),
                        CollectionsCount = collectionsCount,
                        TotalDocuments = totalDocs
                    });
                }
                catch
                {
                    // Skip malformed snapshot files
                }
            }

            return Ok(new
            {
                databaseName = _db.DatabaseNamespace.DatabaseName,
                collectionsCount = stats.Count,
                totalDocuments = stats.Sum(s => s.Count),
                collections = stats,
                backups
            });
        }

        [HttpPost("create")]
        public async Task<IActionResult> CreateBackup()
        {
            var cursor = await _db.ListCollectionNamesAsync();
            var names = (await cursor.ToListAsync())
                .Where(n => !n.StartsWith("system.", StringComparison.OrdinalIgnoreCase))
                .OrderBy(n => n)
                .ToList();

            var jsonSettings = new JsonWriterSettings { OutputMode = JsonOutputMode.CanonicalExtendedJson };
            var collectionsData = new Dictionary<string, List<string>>();
            var stats = new List<CollectionStatDto>();
            long totalDocs = 0;

            foreach (var name in names)
            {
                var col = _db.GetCollection<BsonDocument>(name);
                var docs = await col.Find(FilterDefinition<BsonDocument>.Empty).ToListAsync();
                var serialized = docs.Select(d => d.ToJson(jsonSettings)).ToList();

                collectionsData[name] = serialized;
                totalDocs += docs.Count;
                stats.Add(new CollectionStatDto
                {
                    Name = name,
                    Count = docs.Count
                });
            }

            var now = DateTime.Now;
            var fileName = $"backup_{now:yyyyMMdd_HHmmss}.json";
            var fullPath = Path.Combine(GetBackupDirectory(), fileName);
            var createdAt = now.ToString("O");

            var snapshot = new BackupSnapshotFile
            {
                FileName = fileName,
                CreatedAt = createdAt,
                DatabaseName = _db.DatabaseNamespace.DatabaseName,
                CollectionsCount = stats.Count,
                TotalDocuments = totalDocs,
                Collections = collectionsData
            };

            var json = JsonSerializer.Serialize(snapshot, new JsonSerializerOptions { WriteIndented = false });
            await System.IO.File.WriteAllTextAsync(fullPath, json);

            var fi = new FileInfo(fullPath);

            return Ok(new
            {
                fileName,
                createdAt,
                sizeKb = Math.Round(fi.Length / 1024.0, 1),
                collectionsCount = stats.Count,
                totalDocuments = totalDocs,
                collections = stats
            });
        }

        [HttpPost("restore/{fileName}")]
        public async Task<IActionResult> RestoreBackup(string fileName)
        {
            if (!IsValidBackupFileName(fileName))
            {
                return BadRequest(new { message = "Tên tệp sao lưu không hợp lệ." });
            }

            var fullPath = Path.Combine(GetBackupDirectory(), fileName);
            if (!System.IO.File.Exists(fullPath))
            {
                return NotFound(new { message = "Không tìm thấy bản sao lưu." });
            }

            var json = await System.IO.File.ReadAllTextAsync(fullPath);
            var snapshot = JsonSerializer.Deserialize<BackupSnapshotFile>(json);
            if (snapshot?.Collections == null)
            {
                return BadRequest(new { message = "Nội dung bản sao lưu không hợp lệ." });
            }

            int collectionsRestored = 0;
            long totalDocsRestored = 0;

            foreach (var kvp in snapshot.Collections)
            {
                var col = _db.GetCollection<BsonDocument>(kvp.Key);
                await col.DeleteManyAsync(FilterDefinition<BsonDocument>.Empty);

                var docs = kvp.Value
                    .Where(raw => !string.IsNullOrWhiteSpace(raw))
                    .Select(BsonDocument.Parse)
                    .ToList();

                if (docs.Count > 0)
                {
                    await col.InsertManyAsync(docs);
                    totalDocsRestored += docs.Count;
                }

                collectionsRestored++;
            }

            try
            {
                await _elasticSeeder.SeedAsync();
            }
            catch
            {
                // Best-effort ES sync after MongoDB restore
            }

            var latestStats = await GetLiveCollectionStatsAsync();
            return Ok(new
            {
                restored = true,
                fileName,
                collectionsRestored,
                totalDocumentsRestored = totalDocsRestored,
                collections = latestStats
            });
        }

        [HttpDelete("{fileName}")]
        public IActionResult DeleteBackup(string fileName)
        {
            if (!IsValidBackupFileName(fileName))
            {
                return BadRequest(new { message = "Tên tệp sao lưu không hợp lệ." });
            }

            var fullPath = Path.Combine(GetBackupDirectory(), fileName);
            if (!System.IO.File.Exists(fullPath))
            {
                return NotFound(new { message = "Không tìm thấy bản sao lưu." });
            }

            System.IO.File.Delete(fullPath);
            return Ok(new
            {
                deleted = true,
                fileName
            });
        }
    }

    public class CollectionStatDto
    {
        public string Name { get; set; } = string.Empty;
        public long Count { get; set; }
    }

    public class BackupMetadataDto
    {
        public string FileName { get; set; } = string.Empty;
        public string CreatedAt { get; set; } = string.Empty;
        public double SizeKb { get; set; }
        public int CollectionsCount { get; set; }
        public long TotalDocuments { get; set; }
    }

    public class BackupSnapshotFile
    {
        public string FileName { get; set; } = string.Empty;
        public string CreatedAt { get; set; } = string.Empty;
        public string DatabaseName { get; set; } = string.Empty;
        public int CollectionsCount { get; set; }
        public long TotalDocuments { get; set; }
        public Dictionary<string, List<string>> Collections { get; set; } = new();
    }
}
