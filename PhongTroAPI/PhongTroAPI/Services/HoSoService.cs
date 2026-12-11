using PhongTroAPI.DTOs;
using PhongTroAPI.Entities;
using PhongTroAPI.Repositories.Mongo;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;

namespace PhongTroAPI.Services
{
    public class HoSoService : IHoSoService
    {
        private readonly TaiKhoanRepository _taiKhoanRepo;
        private readonly KhachThueRepository _khachThueRepo;
        private readonly NguoiQuanLyRepository _nguoiQuanLyRepo;
        private readonly CounterRepository _counterRepo;
        private readonly HopDongRepository _hopDongRepo;
        private readonly GraphService _graphService;

        public HoSoService(
            TaiKhoanRepository taiKhoanRepo,
            KhachThueRepository khachThueRepo,
            NguoiQuanLyRepository nguoiQuanLyRepo,
            CounterRepository counterRepo,
            HopDongRepository hopDongRepo,
            GraphService graphService)
        {
            _taiKhoanRepo = taiKhoanRepo;
            _khachThueRepo = khachThueRepo;
            _nguoiQuanLyRepo = nguoiQuanLyRepo;
            _counterRepo = counterRepo;
            _hopDongRepo = hopDongRepo;
            _graphService = graphService;
        }

        public async Task<HoSoDto> LayHoSoBanThanAsync(string? maKhachClaim, string? maTaiKhoanClaim = null, CancellationToken cancellationToken = default)
        {
            int maKhach = await ResolveMaKhachAsync(maKhachClaim, maTaiKhoanClaim);
            var entity = await _khachThueRepo.GetByIdAsync(maKhach);
            if (entity is null)
                throw new KeyNotFoundException($"Không tìm thấy hồ sơ khách thuê với mã {maKhach}.");

            return MapKhachThueToDto(entity);
        }

        public async Task<HoSoDto> TaoHoSoBanThanAsync(string? maTaiKhoanClaim, CapNhatHoSoRequest request, CancellationToken cancellationToken = default)
        {
            int maTaiKhoan = ParsePositiveClaim(maTaiKhoanClaim, "MaTaiKhoan");
            var tk = await _taiKhoanRepo.GetByIdAsync(maTaiKhoan);
            if (tk == null)
                throw new KeyNotFoundException($"Không tìm thấy tài khoản với mã {maTaiKhoan}.");

            if (tk.MaKhach.HasValue)
            {
                var existing = await _khachThueRepo.GetByIdAsync(tk.MaKhach.Value);
                if (existing != null)
                    throw new InvalidOperationException("Tài khoản đã có hồ sơ cá nhân. Vui lòng sử dụng chức năng chỉnh sửa.");
            }

            int newMaKhach = await _counterRepo.GetNextSequenceValueAsync("khachthue_id");
            var entity = new KhachThue
            {
                MaKhach = newMaKhach,
                HoTen = request.HoTen.Trim(),
                Sdt = NormalizeOptional(request.Sdt),
                Email = NormalizeOptional(request.Email),
                Cccd = NormalizeOptional(request.Cccd),
                GioiTinh = NormalizeOptional(request.GioiTinh),
                NgaySinh = request.NgaySinh,
                DiaChiThuongTru = NormalizeOptional(request.DiaChiThuongTru),
                NgayCapCccd = request.NgayCapCccd,
                NoiCapCccd = NormalizeOptional(request.NoiCapCccd),
                TrangThai = "Hoạt động"
            };

            await _khachThueRepo.CreateAsync(entity);
            await _graphService.UpsertKhachThueNodeAsync(entity.MaKhach, entity.HoTen);

            tk.MaKhach = newMaKhach;
            await _taiKhoanRepo.UpdateAsync(tk.MaTaiKhoan, tk);

            return MapKhachThueToDto(entity);
        }

        public async Task<HoSoDto> CapNhatHoSoBanThanAsync(string? maKhachClaim, CapNhatHoSoRequest request, string? maTaiKhoanClaim = null, CancellationToken cancellationToken = default)
        {
            int maKhach = await ResolveMaKhachAsync(maKhachClaim, maTaiKhoanClaim);
            var entity = await _khachThueRepo.GetByIdAsync(maKhach);
            if (entity is null)
                throw new KeyNotFoundException($"Không tìm thấy hồ sơ khách thuê với mã {maKhach} để cập nhật.");

            entity.HoTen = request.HoTen.Trim();
            entity.Sdt = NormalizeOptional(request.Sdt);
            entity.Email = NormalizeOptional(request.Email);
            entity.Cccd = NormalizeOptional(request.Cccd);
            entity.GioiTinh = NormalizeOptional(request.GioiTinh);
            entity.NgaySinh = request.NgaySinh;
            entity.DiaChiThuongTru = NormalizeOptional(request.DiaChiThuongTru);
            entity.NgayCapCccd = request.NgayCapCccd;
            entity.NoiCapCccd = NormalizeOptional(request.NoiCapCccd);

            await _khachThueRepo.UpdateAsync(maKhach, entity);
            await _graphService.UpsertKhachThueNodeAsync(entity.MaKhach, entity.HoTen);

            return MapKhachThueToDto(entity);
        }

        public async Task XoaHoSoBanThanAsync(string? maTaiKhoanClaim, CancellationToken cancellationToken = default)
        {
            int maTaiKhoan = ParsePositiveClaim(maTaiKhoanClaim, "MaTaiKhoan");
            var tk = await _taiKhoanRepo.GetByIdAsync(maTaiKhoan);
            if (tk == null)
                throw new KeyNotFoundException($"Không tìm thấy tài khoản với mã {maTaiKhoan}.");

            if (!tk.MaKhach.HasValue)
                throw new KeyNotFoundException("Tài khoản hiện chưa có hồ sơ cá nhân để xóa.");

            int maKhach = tk.MaKhach.Value;
            var hopDongs = await _hopDongRepo.GetAllAsync();
            bool hasActiveContract = hopDongs.Any(h =>
                h.MaKhach == maKhach &&
                (string.Equals(h.TrangThai, "Đang hiệu lực", StringComparison.OrdinalIgnoreCase) ||
                 string.Equals(h.TrangThai, "Đã ký", StringComparison.OrdinalIgnoreCase)));

            if (hasActiveContract)
                throw new InvalidOperationException("Không thể xóa hồ sơ khi đang có hợp đồng thuê hiệu lực.");

            await _khachThueRepo.DeleteAsync(maKhach);
            await _graphService.DeleteKhachThueNodeAsync(maKhach);

            tk.MaKhach = null;
            await _taiKhoanRepo.UpdateAsync(tk.MaTaiKhoan, tk);
        }

        public async Task<HoSoDto> AdminLayHoSoTheoIdAsync(int maTaiKhoan, CancellationToken cancellationToken = default)
        {
            var tk = await _taiKhoanRepo.GetByIdAsync(maTaiKhoan);
            if (tk == null) throw new KeyNotFoundException($"Không tìm thấy tài khoản với mã {maTaiKhoan}.");

            if (tk.VaiTro == "KhachThue" && tk.MaKhach.HasValue)
            {
                var khach = await _khachThueRepo.GetByIdAsync(tk.MaKhach.Value);
                if (khach is null) throw new KeyNotFoundException($"Không tìm thấy hồ sơ khách thuê liên kết với tài khoản {maTaiKhoan}.");
                return MapKhachThueToDto(khach);
            }
            if (IsManagerRole(tk.VaiTro) && tk.MaQuanLy.HasValue)
            {
                var quanLy = await _nguoiQuanLyRepo.GetByIdAsync(tk.MaQuanLy.Value);
                if (quanLy is null) throw new KeyNotFoundException($"Không tìm thấy hồ sơ người quản lý liên kết với tài khoản {maTaiKhoan}.");
                return MapNguoiQuanLyToDto(quanLy);
            }

            throw new InvalidOperationException($"Tài khoản {maTaiKhoan} có vai trò '{tk.VaiTro}' nhưng thiếu khóa ngoại tương ứng.");
        }

        public async Task<HoSoDto> AdminCapNhatHoSoTheoIdAsync(int maTaiKhoan, AdminCapNhatHoSoRequest request, CancellationToken cancellationToken = default)
        {
            var tk = await _taiKhoanRepo.GetByIdAsync(maTaiKhoan);
            if (tk == null) throw new KeyNotFoundException($"Không tìm thấy tài khoản với mã {maTaiKhoan}.");

            if (tk.VaiTro == "KhachThue" && tk.MaKhach.HasValue)
            {
                var khach = await _khachThueRepo.GetByIdAsync(tk.MaKhach.Value);
                if (khach == null) throw new KeyNotFoundException($"Không tìm thấy hồ sơ khách thuê mã {tk.MaKhach} để cập nhật.");

                khach.HoTen = request.HoTen.Trim();
                khach.Sdt = NormalizeOptional(request.Sdt);
                khach.Email = NormalizeOptional(request.Email);
                khach.TrangThai = request.TrangThai ?? khach.TrangThai;
                khach.Cccd = NormalizeOptional(request.Cccd);
                khach.GioiTinh = NormalizeOptional(request.GioiTinh);
                khach.NgaySinh = request.NgaySinh;
                khach.DiaChiThuongTru = NormalizeOptional(request.DiaChiThuongTru);
                khach.NgayCapCccd = request.NgayCapCccd;
                khach.NoiCapCccd = NormalizeOptional(request.NoiCapCccd);

                await _khachThueRepo.UpdateAsync(tk.MaKhach.Value, khach);
                await _graphService.UpsertKhachThueNodeAsync(khach.MaKhach, khach.HoTen);
                return MapKhachThueToDto(khach);
            }
            if (IsManagerRole(tk.VaiTro) && tk.MaQuanLy.HasValue)
            {
                var quanLy = await _nguoiQuanLyRepo.GetByIdAsync(tk.MaQuanLy.Value);
                if (quanLy == null) throw new KeyNotFoundException($"Không tìm thấy hồ sơ người quản lý mã {tk.MaQuanLy} để cập nhật.");

                quanLy.HoTen = request.HoTen.Trim();
                quanLy.Sdt = NormalizeOptional(request.Sdt);
                quanLy.Email = NormalizeOptional(request.Email);
                quanLy.TrangThai = request.TrangThai ?? quanLy.TrangThai;

                await _nguoiQuanLyRepo.UpdateAsync(tk.MaQuanLy.Value, quanLy);
                return MapNguoiQuanLyToDto(quanLy);
            }

            throw new InvalidOperationException($"Tài khoản {maTaiKhoan} có vai trò '{tk.VaiTro}' nhưng thiếu khóa ngoại tương ứng.");
        }

        private async Task<int> ResolveMaKhachAsync(string? maKhachClaim, string? maTaiKhoanClaim)
        {
            if (int.TryParse(maTaiKhoanClaim, out int maTaiKhoan) && maTaiKhoan > 0)
            {
                var tk = await _taiKhoanRepo.GetByIdAsync(maTaiKhoan);
                if (tk != null)
                {
                    if (!tk.MaKhach.HasValue)
                        throw new KeyNotFoundException("Tài khoản hiện chưa có hồ sơ cá nhân.");
                    return tk.MaKhach.Value;
                }
            }

            return ParsePositiveClaim(maKhachClaim, "MaKhach");
        }

        private static int ParsePositiveClaim(string? claimValue, string claimName)
        {
            if (!int.TryParse(claimValue, out int val) || val <= 0)
                throw new UnauthorizedAccessException($"Token không chứa claim '{claimName}' hợp lệ. Vui lòng đăng nhập lại.");
            return val;
        }

        private static bool IsManagerRole(string? role) =>
            string.Equals(role, "NguoiQuanLy", StringComparison.OrdinalIgnoreCase) ||
            string.Equals(role, "Admin", StringComparison.OrdinalIgnoreCase) ||
            string.Equals(role, "QuanLy", StringComparison.OrdinalIgnoreCase);

        private static string? NormalizeOptional(string? value) =>
            string.IsNullOrWhiteSpace(value) ? null : value.Trim();

        private static HoSoDto MapKhachThueToDto(KhachThue entity) => new()
        {
            MaHoSo = entity.MaKhach,
            VaiTro = "KhachThue",
            HoTen = entity.HoTen,
            Sdt = entity.Sdt,
            Email = entity.Email,
            TrangThai = entity.TrangThai,
            Cccd = entity.Cccd,
            NgaySinh = entity.NgaySinh,
            GioiTinh = entity.GioiTinh,
            DiaChiThuongTru = entity.DiaChiThuongTru,
            NgayCapCccd = entity.NgayCapCccd,
            NoiCapCccd = entity.NoiCapCccd,
            SoTaiKhoan = null,
            TenTaiKhoan = null,
            MaNganHang = null,
            NgayTao = null
        };

        private static HoSoDto MapNguoiQuanLyToDto(NguoiQuanLy entity) => new()
        {
            MaHoSo = entity.MaQuanLy,
            VaiTro = "NguoiQuanLy",
            HoTen = entity.HoTen,
            Sdt = entity.Sdt,
            Email = entity.Email,
            TrangThai = entity.TrangThai,
            SoTaiKhoan = entity.ThongTinNganHang?.SoTaiKhoan,
            TenTaiKhoan = entity.ThongTinNganHang?.ChuTaiKhoan,
            MaNganHang = entity.ThongTinNganHang?.MaNganHang,
            NgayTao = entity.NgayTao,
            Cccd = null,
            NgaySinh = null,
            GioiTinh = null,
            DiaChiThuongTru = null,
            NgayCapCccd = null,
            NoiCapCccd = null
        };
    }
}
