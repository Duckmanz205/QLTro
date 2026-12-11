using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using PhongTroAPI.Entities;
using System.Threading.Tasks;
using System.Collections.Generic;
using PhongTroAPI.Repositories.Mongo;
using PhongTroAPI.Services;
using System.Linq;

namespace PhongTroAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize]
    public class KhachThueController : ControllerBase
    {
        private readonly KhachThueRepository _khachThueRepo;
        private readonly HopDongRepository _hopDongRepo;
        private readonly PhongRepository _phongRepo;
        private readonly CoSoRepository _coSoRepo;
        private readonly CounterRepository _counterRepo;
        private readonly TaiKhoanRepository _taiKhoanRepo;
        private readonly GraphService _graphService;

        public KhachThueController(
            KhachThueRepository khachThueRepo,
            HopDongRepository hopDongRepo,
            PhongRepository phongRepo,
            CoSoRepository coSoRepo,
            CounterRepository counterRepo,
            TaiKhoanRepository taiKhoanRepo,
            GraphService graphService)
        {
            _khachThueRepo = khachThueRepo;
            _hopDongRepo = hopDongRepo;
            _phongRepo = phongRepo;
            _coSoRepo = coSoRepo;
            _counterRepo = counterRepo;
            _taiKhoanRepo = taiKhoanRepo;
            _graphService = graphService;
        }

        // GET: api/KhachThue
        [HttpGet]
        public async Task<ActionResult<IEnumerable<KhachThue>>> GetKhachThues()
        {
            var khachThues = await _khachThueRepo.GetAllAsync();
            return Ok(khachThues);
        }

        // GET: api/KhachThue/5
        [HttpGet("{id}")]
        public async Task<ActionResult<KhachThue>> GetKhachThue(int id)
        {
            var maQuanLyClaim = User.FindFirst("MaQuanLy")?.Value;
            if (int.TryParse(maQuanLyClaim, out int maQuanLy))
            {
                var belongsToAdmin = await VerifyOwnershipAsync(id, maQuanLy);
                if (!belongsToAdmin)
                {
                    return Forbid();
                }
            }

            var khachThue = await _khachThueRepo.GetByIdAsync(id);

            if (khachThue == null)
            {
                return NotFound();
            }

            return khachThue;
        }

        // PUT: api/KhachThue/5
        [HttpPut("{id}")]
        public async Task<IActionResult> PutKhachThue(int id, KhachThue khachThue)
        {
            if (id != khachThue.MaKhach)
            {
                return BadRequest("ID không khớp");
            }

            var maQuanLyClaim = User.FindFirst("MaQuanLy")?.Value;
            if (int.TryParse(maQuanLyClaim, out int maQuanLy))
            {
                var belongsToAdmin = await VerifyOwnershipAsync(id, maQuanLy);
                if (!belongsToAdmin)
                {
                    return Forbid();
                }
            }

            var existingKhach = await _khachThueRepo.GetByIdAsync(id);
            if (existingKhach == null)
            {
                return NotFound("Không tìm thấy khách thuê");
            }

            existingKhach.HoTen = khachThue.HoTen;
            existingKhach.Sdt = khachThue.Sdt;
            existingKhach.Email = khachThue.Email;
            existingKhach.Cccd = khachThue.Cccd;
            existingKhach.GioiTinh = khachThue.GioiTinh;
            existingKhach.NgaySinh = khachThue.NgaySinh;
            existingKhach.DiaChiThuongTru = khachThue.DiaChiThuongTru;
            existingKhach.NgayCapCccd = khachThue.NgayCapCccd;
            existingKhach.NoiCapCccd = khachThue.NoiCapCccd;
            existingKhach.TrangThai = khachThue.TrangThai ?? existingKhach.TrangThai;

            await _khachThueRepo.UpdateAsync(id, existingKhach);
            await _graphService.UpsertKhachThueNodeAsync(existingKhach.MaKhach, existingKhach.HoTen);

            return NoContent();
        }

        // POST: api/KhachThue
        [HttpPost]
        public async Task<ActionResult<KhachThue>> CreateKhachThue([FromBody] KhachThue khachThue)
        {
            if (string.IsNullOrWhiteSpace(khachThue.HoTen))
            {
                return BadRequest(new { message = "Họ tên khách thuê không được để trống." });
            }

            khachThue.MaKhach = await _counterRepo.GetNextSequenceValueAsync("khachthue_id");
            khachThue.HoTen = khachThue.HoTen.Trim();
            khachThue.TrangThai ??= "Hoạt động";

            await _khachThueRepo.CreateAsync(khachThue);
            await _graphService.UpsertKhachThueNodeAsync(khachThue.MaKhach, khachThue.HoTen);
            return CreatedAtAction(nameof(GetKhachThue), new { id = khachThue.MaKhach }, khachThue);
        }

        // DELETE: api/KhachThue/5
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteKhachThue(int id)
        {
            var existingKhach = await _khachThueRepo.GetByIdAsync(id);
            if (existingKhach == null)
            {
                return NotFound(new { message = "Không tìm thấy khách thuê." });
            }

            var hopDongs = await _hopDongRepo.GetAllAsync();
            bool hasActiveContract = hopDongs.Any(h =>
                h.MaKhach == id &&
                (string.Equals(h.TrangThai, "Đang hiệu lực", System.StringComparison.OrdinalIgnoreCase) ||
                 string.Equals(h.TrangThai, "Đã ký", System.StringComparison.OrdinalIgnoreCase)));

            if (hasActiveContract)
            {
                return BadRequest(new { message = "Không thể xóa hồ sơ khách thuê đang có hợp đồng hiệu lực." });
            }

            await _khachThueRepo.DeleteAsync(id);
            await _graphService.DeleteKhachThueNodeAsync(id);

            // Gỡ liên kết MaKhach trên tài khoản nếu có
            var allAccounts = await _taiKhoanRepo.GetAllAsync();
            foreach (var acc in allAccounts.Where(a => a.MaKhach == id))
            {
                acc.MaKhach = null;
                await _taiKhoanRepo.UpdateAsync(acc.MaTaiKhoan, acc);
            }

            return NoContent();
        }

        private async Task<bool> VerifyOwnershipAsync(int maKhach, int maQuanLy)
        {
            var hopDongs = await _hopDongRepo.GetAllAsync();
            var khachHopDongs = hopDongs.Where(h => h.MaKhach == maKhach).ToList();

            // Khách thuê mới chưa có hợp đồng nào -> cho phép quản lý xem/sửa
            if (khachHopDongs.Count == 0)
            {
                return true;
            }

            foreach (var hd in khachHopDongs)
            {
                var phong = await _phongRepo.GetByIdAsync(hd.MaPhong);
                if (phong != null)
                {
                    var coSo = await _coSoRepo.GetByIdAsync(phong.MaCoSo);
                    if (coSo != null && coSo.MaQuanLy == maQuanLy)
                    {
                        return true;
                    }
                }
            }
            return false;
        }
    }
}
