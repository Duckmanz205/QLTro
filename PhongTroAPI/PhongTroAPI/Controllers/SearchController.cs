using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using PhongTroAPI.Entities;
using PhongTroAPI.Repositories.Elastic;
using PhongTroAPI.Repositories.Mongo;
using PhongTroAPI.Services;
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PhongTroAPI.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class SearchController : ControllerBase
    {
        private readonly SearchRepository _searchRepo;
        private readonly GraphService _graphService;
        private readonly PhongRepository _phongRepo;
        private readonly CoSoRepository _coSoRepo;
        private readonly NguoiQuanLyRepository _quanLyRepo;
        private readonly TienIchRepository _tienIchRepo;

        public SearchController(
            SearchRepository searchRepo,
            GraphService graphService,
            PhongRepository phongRepo,
            CoSoRepository coSoRepo,
            NguoiQuanLyRepository quanLyRepo,
            TienIchRepository tienIchRepo)
        {
            _searchRepo = searchRepo;
            _graphService = graphService;
            _phongRepo = phongRepo;
            _coSoRepo = coSoRepo;
            _quanLyRepo = quanLyRepo;
            _tienIchRepo = tienIchRepo;
        }

        [HttpGet("phong")]
        [AllowAnonymous]
        public async Task<IActionResult> SearchPhong([FromQuery] string? keyword, [FromQuery] decimal? minPrice, [FromQuery] decimal? maxPrice)
        {
            var results = await _searchRepo.SearchPhongAsync(keyword, minPrice, maxPrice);
            return Ok(results);
        }

        [HttpGet("recommendations/{maKhach}")]
        [AllowAnonymous]
        public async Task<IActionResult> GetRecommendations(int maKhach)
        {
            var results = await _graphService.GetRecommendationsAsync(maKhach);
            return Ok(results);
        }

        [HttpGet("phong/view")]
        [AllowAnonymous]
        public async Task<IActionResult> SearchPhongView(
            [FromQuery] string? keyword,
            [FromQuery] decimal? minPrice,
            [FromQuery] decimal? maxPrice,
            [FromQuery] bool onlyAvailable = true)
        {
            try
            {
                var esResult = await _searchRepo.SearchPhongWithMetaAsync(keyword, minPrice, maxPrice, onlyAvailable);
                var items = await BuildPhongViewListAsync(esResult.Documents.Select(d => d.Id), onlyAvailable);

                return Ok(new
                {
                    source = "Elasticsearch",
                    tookMs = esResult.TookMs,
                    total = items.Count,
                    items
                });
            }
            catch
            {
                var fallbackItems = await FallbackSearchMongoAsync(keyword, minPrice, maxPrice, onlyAvailable);
                return Ok(new
                {
                    source = "MongoDB Fallback",
                    tookMs = 0L,
                    total = fallbackItems.Count,
                    items = fallbackItems
                });
            }
        }

        [HttpGet("recommendations/{maKhach}/view")]
        [AllowAnonymous]
        public async Task<IActionResult> GetRecommendationsView(int maKhach)
        {
            try
            {
                var rawIds = await _graphService.GetRecommendationsAsync(maKhach);
                var ids = rawIds
                    .Select(id => int.TryParse(id, out var parsed) ? parsed : 0)
                    .Where(id => id > 0)
                    .Distinct()
                    .ToList();

                var items = await BuildPhongViewListAsync(ids, onlyAvailable: true);
                if (items.Count == 0 && ids.Count > 0)
                {
                    items = await BuildPhongViewListAsync(ids, onlyAvailable: false);
                }

                if (items.Count > 0)
                {
                    return Ok(new
                    {
                        source = "Neo4j",
                        maKhach,
                        total = items.Count,
                        items
                    });
                }
            }
            catch
            {
                // Fallback below when Neo4j is temporarily unreachable
            }

            var fallback = await FallbackTopAvailableAsync(5);
            return Ok(new
            {
                source = "MongoDB Fallback",
                maKhach,
                total = fallback.Count,
                items = fallback
            });
        }

        [HttpPost("view")]
        [AllowAnonymous]
        public async Task<IActionResult> RecordRoomView([FromBody] RecordViewRequest request)
        {
            if (request == null)
            {
                return BadRequest(new { message = "Dữ liệu không hợp lệ." });
            }

            var maKhachClaim = User.FindFirst("MaKhach")?.Value;
            int maKhach = int.TryParse(maKhachClaim, out var claimId) && claimId > 0
                ? claimId
                : request.MaKhach;

            if (maKhach <= 0 || request.MaPhong <= 0)
            {
                return BadRequest(new { message = "MaKhach và MaPhong phải hợp lệ." });
            }

            await _graphService.AddViewRelationAsync(maKhach, request.MaPhong);
            return Ok(new
            {
                recorded = true,
                maKhach,
                maPhong = request.MaPhong,
                relation = "[:XEM]"
            });
        }

        private async Task<List<object>> BuildPhongViewListAsync(IEnumerable<int> orderedRoomIds, bool onlyAvailable = false)
        {
            var idList = orderedRoomIds.Distinct().ToList();
            if (idList.Count == 0)
            {
                return new List<object>();
            }

            var tatCaPhong = await _phongRepo.GetAllAsync();
            var tatCaCoSo = await _coSoRepo.GetAllAsync();
            var tatCaQuanLy = await _quanLyRepo.GetAllAsync();
            var tienIchMap = await TienIchResolver.BuildNameLookupAsync(_tienIchRepo);

            var phongMap = tatCaPhong.ToDictionary(p => p.MaPhong);
            var coSoMap = tatCaCoSo.ToDictionary(c => c.MaCoSo);
            var quanLyMap = tatCaQuanLy.ToDictionary(q => q.MaQuanLy);

            var result = new List<object>();
            foreach (var roomId in idList)
            {
                if (!phongMap.TryGetValue(roomId, out var p)) continue;
                if (onlyAvailable && !string.Equals(p.TrangThai?.Trim(), "Trống", StringComparison.OrdinalIgnoreCase))
                {
                    continue;
                }

                coSoMap.TryGetValue(p.MaCoSo, out var cs);
                result.Add(MapPhongToViewDto(p, cs, quanLyMap, tienIchMap));
            }

            return result;
        }

        private async Task<List<object>> FallbackSearchMongoAsync(
            string? keyword,
            decimal? minPrice,
            decimal? maxPrice,
            bool onlyAvailable)
        {
            var tatCaPhong = await _phongRepo.GetAllAsync();
            var tatCaCoSo = await _coSoRepo.GetAllAsync();
            var tatCaQuanLy = await _quanLyRepo.GetAllAsync();
            var tienIchMap = await TienIchResolver.BuildNameLookupAsync(_tienIchRepo);

            var coSoMap = tatCaCoSo.ToDictionary(c => c.MaCoSo);
            var quanLyMap = tatCaQuanLy.ToDictionary(q => q.MaQuanLy);
            var normalizedKeyword = NormalizeText(keyword);

            var result = new List<object>();
            foreach (var p in tatCaPhong.OrderBy(x => x.MaPhong))
            {
                if (onlyAvailable && !string.Equals(p.TrangThai?.Trim(), "Trống", StringComparison.OrdinalIgnoreCase))
                {
                    continue;
                }
                if (minPrice.HasValue && p.GiaThue < minPrice.Value) continue;
                if (maxPrice.HasValue && p.GiaThue > maxPrice.Value) continue;

                coSoMap.TryGetValue(p.MaCoSo, out var cs);
                if (!string.IsNullOrEmpty(normalizedKeyword))
                {
                    var tienIchText = string.Join(" ", TienIchResolver.ResolveNames(p.TienIches, tienIchMap));
                    var haystack = NormalizeText($"{p.SoPhong} {p.MoTa} {cs?.TenCoSo} {cs?.DiaChi} {tienIchText}");
                    if (!haystack.Contains(normalizedKeyword, StringComparison.Ordinal))
                    {
                        continue;
                    }
                }

                result.Add(MapPhongToViewDto(p, cs, quanLyMap, tienIchMap));
            }

            return result;
        }

        private async Task<List<object>> FallbackTopAvailableAsync(int limit)
        {
            var tatCaPhong = await _phongRepo.GetAllAsync();
            var tatCaCoSo = await _coSoRepo.GetAllAsync();
            var tatCaQuanLy = await _quanLyRepo.GetAllAsync();
            var tienIchMap = await TienIchResolver.BuildNameLookupAsync(_tienIchRepo);

            var coSoMap = tatCaCoSo.ToDictionary(c => c.MaCoSo);
            var quanLyMap = tatCaQuanLy.ToDictionary(q => q.MaQuanLy);

            return tatCaPhong
                .Where(p => string.Equals(p.TrangThai?.Trim(), "Trống", StringComparison.OrdinalIgnoreCase))
                .OrderBy(p => p.MaPhong)
                .Take(limit)
                .Select(p =>
                {
                    coSoMap.TryGetValue(p.MaCoSo, out var cs);
                    return MapPhongToViewDto(p, cs, quanLyMap, tienIchMap);
                })
                .ToList();
        }

        private static object MapPhongToViewDto(
            Phong p,
            CoSo? cs,
            Dictionary<int, NguoiQuanLy> quanLyMap,
            IReadOnlyDictionary<int, string> tienIchMap)
        {
            var maQuanLy = cs?.MaQuanLy ?? 1;
            var tenQuanLy = cs?.MaQuanLy != null && quanLyMap.TryGetValue(cs.MaQuanLy.Value, out var ql)
                ? ql.HoTen
                : "Admin";

            return new
            {
                p.MaPhong,
                p.MaCoSo,
                TenCoSo = cs?.TenCoSo ?? "",
                DiaChi = cs?.DiaChi ?? "",
                p.SoPhong,
                p.Tang,
                p.DienTich,
                p.GiaThue,
                p.SoNguoiToiDa,
                p.TrangThai,
                p.MoTa,
                NguoiQuanLyId = maQuanLy,
                TenNguoiQuanLy = tenQuanLy,
                HinhAnhPhong = p.HinhAnhPhongs?.FirstOrDefault()?.Url,
                HinhAnhCoSo = cs?.HinhAnhCoSos?.FirstOrDefault()?.Url,
                TienIches = TienIchResolver.ResolveNames(p.TienIches, tienIchMap),
                Latitude = cs?.Latitude,
                Longitude = cs?.Longitude
            };
        }

        private static string NormalizeText(string? input)
        {
            if (string.IsNullOrWhiteSpace(input)) return string.Empty;
            var normalized = input.Trim().ToLowerInvariant().Normalize(NormalizationForm.FormD);
            var sb = new StringBuilder(normalized.Length);
            foreach (var ch in normalized)
            {
                if (CharUnicodeInfo.GetUnicodeCategory(ch) != UnicodeCategory.NonSpacingMark)
                {
                    sb.Append(ch == 'đ' ? 'd' : ch);
                }
            }
            return sb.ToString().Normalize(NormalizationForm.FormC);
        }
    }

    public class RecordViewRequest
    {
        public int MaKhach { get; set; }
        public int MaPhong { get; set; }
    }
}
