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
using System.Threading.Tasks;

namespace PhongTroAPI.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    [Authorize(Roles = "Admin,NguoiQuanLy")]
    public class BackupController : ControllerBase
    {
        private readonly MongoDbContext _mongoContext;
        private readonly IWebHostEnvironment _env;
        private readonly ElasticSeeder _elasticSeeder;
        private readonly Neo4jSeeder _neo4jSeeder;

        private static readonly JsonWriterSettings ExtendedJsonSettings = new()
        {
            OutputMode = JsonOutputMode.CanonicalExtendedJson
        };

        private static readonly JsonSerializerOptions FileJsonOptions = new()
        {
            WriteIndented = false,
            PropertyNameCaseInsensitive = true
        };

        public BackupController(
            MongoDbContext mongoContext,
            IWebHostEnvironment env,
            ElasticSeeder elasticSeeder,
            Neo4jSeeder neo4jSeeder)
        {
            _mongoContext = mongoContext;
            _env = env;
            _elasticSeeder = elasticSeeder;
            _neo4jSeeder = neo4jSeeder;
        }

        private string GetBackupDirectory()
        {
            var dir = Path.Combine(_env.ContentRootPath, "Backups");
            Directory.CreateDirectory(dir);
            return dir;
        }

        private bool TryResolveBackupFile(string fileName, out string fullPath)
        {
            fullPath = string.Empty;
            if (string.IsNullOrWhiteSpace(fileName)) return false;

            var trimmed = fileName.Trim();
            if (Path.GetFileName(trimmed) != trimmed) return false;
            if (!trimmed.StartsWith("backup_", StringComparison.Ordinal)) return false;
            if (!trimmed.EndsWith(".json", StringComparison.OrdinalIgnoreCase)) return false;
            if (trimmed.Contains("..", StringComparison.Ordinal)) return false;

            var dir = GetBackupDirectory();
            var candidate = Path.GetFullPath(Path.Combine(dir, trimmed));
            var dirWithSep = Path.GetFullPath(dir).TrimEnd(Path.DirectorySeparatorChar) + Path.DirectorySeparatorChar;
            if (!candidate.StartsWith(dirWithSep, StringComparison.OrdinalIgnoreCase)) return false;

            fullPath = candidate;
            return true;
        }

        private async Task<List<string>> GetCollectionNamesAsync()
        {
            using var cursor = await _mongoContext.Database.ListCollectionNamesAsync();
            var names = await cursor.ToListAsync();
            return names
                .Where(n => !string.IsNullOrWhiteSpace(n) && !n.StartsWith("system.", StringComparison.OrdinalIgnoreCase))
                .OrderBy(n => n, StringComparer.OrdinalIgnoreCase)
                .ToList();
        }

        [HttpGet("status")]
        public async Task<IActionResult> GetStatus()
        {
            var names = await GetCollectionNamesAsync();
            long totalDocs = 0;

            foreach (var name in names)
            {
                var col = _mongoContext.Database.GetCollection<BsonDocument>(name);
                totalDocs += await col.CountDocumentsAsync(FilterDefinition<BsonDocument>.Empty);
            }

            var backupDir = GetBackupDirectory();
            var files = Directory
                .GetFiles(backupDir, "backup_*.json")
                .Select(path => new FileInfo(path))
                .OrderByDescending(f => f.Name, StringComparer.Ordinal)
                .ToList();

            var backups = new List<object>();
            foreach (var fi in files)
            {
                DateTime createdAt = fi.CreationTime;
                int fileDocuments = 0;

                try
                {
                    var raw = await System.IO.File.ReadAllTextAsync(fi.FullName);
                    var snapshot = JsonSerializer.Deserialize<BackupSnapshotFile>(raw, FileJsonOptions);
                    if (snapshot != null)
                    {
                        createdAt = snapshot.CreatedAt;
                        fileDocuments = snapshot.TotalDocuments;
                    }
                }
                catch
                {
                    // Return basic file metadata if a snapshot header cannot be parsed
                }

                backups.Add(new
                {
                    fileName = fi.Name,
                    createdAt,
                    sizeBytes = fi.Length,
                    totalDocuments = fileDocuments
                });
            }

            return Ok(new
            {
                totalDocuments = totalDocs,
                backups
            });
        }

        [HttpPost("create")]
        public async Task<IActionResult> CreateBackup()
        {
            var names = await GetCollectionNamesAsync();
            var data = new Dictionary<string, List<string>>();
            int totalDocuments = 0;

            foreach (var name in names)
            {
                var col = _mongoContext.Database.GetCollection<BsonDocument>(name);
                var docs = await col.Find(FilterDefinition<BsonDocument>.Empty).ToListAsync();
                var jsonDocs = docs.Select(d => d.ToJson(ExtendedJsonSettings)).ToList();

                data[name] = jsonDocs;
                totalDocuments += jsonDocs.Count;
            }

            var createdAt = DateTime.Now;
            var fileName = $"backup_{createdAt:yyyyMMdd_HHmmss}.json";
            var fullPath = Path.Combine(GetBackupDirectory(), fileName);

            var snapshot = new BackupSnapshotFile
            {
                CreatedAt = createdAt,
                Database = _mongoContext.Database.DatabaseNamespace.DatabaseName,
                TotalCollections = data.Count,
                TotalDocuments = totalDocuments,
                Collections = data
            };

            var serialized = JsonSerializer.Serialize(snapshot, FileJsonOptions);
            await System.IO.File.WriteAllTextAsync(fullPath, serialized);
            var sizeBytes = new FileInfo(fullPath).Length;

            return Ok(new
            {
                fileName,
                createdAt,
                sizeBytes,
                totalDocuments = snapshot.TotalDocuments
            });
        }

        [HttpPost("restore/{fileName}")]
        public async Task<IActionResult> RestoreBackup(string fileName)
        {
            if (!TryResolveBackupFile(fileName, out var fullPath))
            {
                return BadRequest(new { message = "Tên file sao lưu không hợp lệ." });
            }

            if (!System.IO.File.Exists(fullPath))
            {
                return NotFound(new { message = "Không tìm thấy file sao lưu." });
            }

            var raw = await System.IO.File.ReadAllTextAsync(fullPath);
            var snapshot = JsonSerializer.Deserialize<BackupSnapshotFile>(raw, FileJsonOptions);
            if (snapshot == null || snapshot.Collections == null)
            {
                return BadRequest(new { message = "File sao lưu bị hỏng hoặc sai định dạng." });
            }

            int restoredDocuments = 0;
            var restoredNames = new HashSet<string>(StringComparer.OrdinalIgnoreCase);

            foreach (var kv in snapshot.Collections)
            {
                var targetCol = _mongoContext.Database.GetCollection<BsonDocument>(kv.Key);
                var docs = kv.Value.Select(BsonDocument.Parse).ToList();

                await targetCol.DeleteManyAsync(FilterDefinition<BsonDocument>.Empty);
                if (docs.Count > 0)
                {
                    await targetCol.InsertManyAsync(docs);
                }

                restoredDocuments += docs.Count;
                restoredNames.Add(kv.Key);
            }

            if (restoredNames.Contains("Phong") || restoredNames.Contains("CoSo"))
            {
                try
                {
                    await _elasticSeeder.SeedAsync();
                }
                catch
                {
                    // Best-effort Elasticsearch sync after MongoDB restore
                }
            }

            if (restoredNames.Contains("Phong") || restoredNames.Contains("KhachThue") ||
                restoredNames.Contains("LichHenXemPhong") || restoredNames.Contains("HopDongThue"))
            {
                try
                {
                    await _neo4jSeeder.SeedAsync();
                }
                catch
                {
                    // Best-effort Neo4j sync after MongoDB restore
                }
            }

            return Ok(new
            {
                restored = true,
                fileName,
                restoredDocuments
            });
        }

        [HttpDelete("{fileName}")]
        public IActionResult DeleteBackup(string fileName)
        {
            if (!TryResolveBackupFile(fileName, out var fullPath))
            {
                return BadRequest(new { message = "Tên file sao lưu không hợp lệ." });
            }

            if (!System.IO.File.Exists(fullPath))
            {
                return NotFound(new { message = "Không tìm thấy file sao lưu." });
            }

            System.IO.File.Delete(fullPath);
            return Ok(new { deleted = true, fileName });
        }

        private class BackupSnapshotFile
        {
            public DateTime CreatedAt { get; set; }
            public string Database { get; set; } = string.Empty;
            public int TotalCollections { get; set; }
            public int TotalDocuments { get; set; }
            public Dictionary<string, List<string>> Collections { get; set; } = new();
        }
    }
}
