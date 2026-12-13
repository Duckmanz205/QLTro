using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using PhongTroAPI.Entities;
using PhongTroAPI.Entities.Search;
using PhongTroAPI.Repositories.Elastic;
using PhongTroAPI.Repositories.Mongo;

namespace PhongTroAPI.Services
{
    public class SyncService
    {
        private readonly SearchRepository _searchRepo;
        private readonly TienIchRepository _tienIchRepo;

        public SyncService(SearchRepository searchRepo, TienIchRepository tienIchRepo)
        {
            _searchRepo = searchRepo;
            _tienIchRepo = tienIchRepo;
        }

        public async Task<Dictionary<int, string>> BuildTienIchLookupAsync()
        {
            return await TienIchResolver.BuildNameLookupAsync(_tienIchRepo);
        }

        public async Task SyncPhongToElasticAsync(
            Phong phong,
            CoSo coso,
            IReadOnlyDictionary<int, string>? tienIchLookup = null)
        {
            tienIchLookup ??= await TienIchResolver.BuildNameLookupAsync(_tienIchRepo);
            var tenTienIches = TienIchResolver.ResolveNames(phong.TienIches, tienIchLookup);
            var joinedTienIches = string.Join(" ", tenTienIches);

            var doc = new PhongSearchDoc
            {
                Id = phong.MaPhong,
                TenPhong = phong.SoPhong ?? string.Empty,
                TenCoSo = coso.TenCoSo ?? string.Empty,
                DiaChi = coso.DiaChi ?? string.Empty,
                GiaThue = phong.GiaThue,
                DienTich = (decimal)(phong.DienTich ?? 0),
                SoNguoiToiDa = phong.SoNguoiToiDa ?? 0,
                MoTa = phong.MoTa,
                TrangThai = phong.TrangThai == "Trống" ? 1 : 0,
                MaCoSo = coso.MaCoSo,
                TienIch = phong.TienIches.Select(t => t.MaTienIch).ToList(),
                TenTienIches = tenTienIches,
                TenPhongKhongDau = VietnameseTextHelper.NormalizeForSearch(phong.SoPhong),
                TenCoSoKhongDau = VietnameseTextHelper.NormalizeForSearch(coso.TenCoSo),
                DiaChiKhongDau = VietnameseTextHelper.NormalizeForSearch(coso.DiaChi),
                MoTaKhongDau = VietnameseTextHelper.NormalizeForSearch(phong.MoTa),
                TenTienIchesKhongDau = VietnameseTextHelper.NormalizeForSearch(joinedTienIches)
            };
            await _searchRepo.IndexPhongAsync(doc);
        }

        public async Task SyncCoSoPhongsToElasticAsync(CoSo coso, IEnumerable<Phong> phongs)
        {
            var tienIchLookup = await TienIchResolver.BuildNameLookupAsync(_tienIchRepo);
            foreach (var phong in phongs)
            {
                await SyncPhongToElasticAsync(phong, coso, tienIchLookup);
            }
        }

        public async Task DeletePhongFromElasticAsync(int maPhong)
        {
            await _searchRepo.DeletePhongAsync(maPhong);
        }
    }
}
