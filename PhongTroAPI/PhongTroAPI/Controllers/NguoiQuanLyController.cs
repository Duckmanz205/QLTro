using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using PhongTroAPI.Entities;
using PhongTroAPI.Repositories.Mongo;
using System.Linq;
using System.Threading.Tasks;

namespace PhongTroAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize]
    public class NguoiQuanLyController : ControllerBase
    {
        private readonly NguoiQuanLyRepository _quanLyRepo;
        private readonly NganHangRepository _nganHangRepo;
        private readonly CounterRepository _counterRepo;

        public NguoiQuanLyController(
            NguoiQuanLyRepository quanLyRepo,
            NganHangRepository nganHangRepo,
            CounterRepository counterRepo)
        {
            _quanLyRepo = quanLyRepo;
            _nganHangRepo = nganHangRepo;
            _counterRepo = counterRepo;
        }

        [HttpGet("{id}")]
        public async Task<ActionResult<NguoiQuanLy>> GetNguoiQuanLy(int id)
        {
            var nguoiQuanLy = await _quanLyRepo.GetByIdAsync(id);
            if (nguoiQuanLy == null) return NotFound();

            if (nguoiQuanLy.ThongTinNganHang != null && nguoiQuanLy.ThongTinNganHang.MaNganHang.HasValue)
            {
                var bank = await _nganHangRepo.GetByIdAsync(nguoiQuanLy.ThongTinNganHang.MaNganHang.Value);
                if (bank != null)
                {
                    if (nguoiQuanLy.ThongTinNganHang != null) nguoiQuanLy.ThongTinNganHang.TenNganHang = bank.TenNganHang;
                }
            }

            return nguoiQuanLy;
        }

        [HttpPut("{id}")]
        public async Task<IActionResult> PutNguoiQuanLy(int id, NguoiQuanLy nguoiQuanLy)
        {
            if (id != nguoiQuanLy.MaQuanLy) return BadRequest();

            var existingManager = await _quanLyRepo.GetByIdAsync(id);
            if (existingManager == null) return NotFound();

            if (existingManager.ThongTinNganHang == null)
                existingManager.ThongTinNganHang = new PhongTroAPI.Entities.Embedded.ThongTinNganHangItem();

            if (!string.IsNullOrWhiteSpace(nguoiQuanLy.ThongTinNganHang?.TenNganHang))
            {
                var bankName = nguoiQuanLy.ThongTinNganHang.TenNganHang.Trim();
                var allBanks = await _nganHangRepo.GetAllAsync();
                var bank = allBanks.FirstOrDefault(b => b.TenNganHang == bankName || b.TenVietTat == bankName);

                if (bank == null)
                {
                    int newMaNganHang = await _counterRepo.GetNextSequenceValueAsync("nganhang_id");
                    bank = new NganHang { MaNganHang = newMaNganHang, TenNganHang = bankName, MaBin = "0000" };
                    await _nganHangRepo.CreateAsync(bank);
                }
                existingManager.ThongTinNganHang.MaNganHang = bank.MaNganHang;
                existingManager.ThongTinNganHang.TenNganHang = bank.TenNganHang ?? bankName;
            }
            else
            {
                existingManager.ThongTinNganHang.MaNganHang = null;
                existingManager.ThongTinNganHang.TenNganHang = null;
            }

            existingManager.HoTen = nguoiQuanLy.HoTen;
            existingManager.Sdt = string.IsNullOrWhiteSpace(nguoiQuanLy.Sdt) ? null : nguoiQuanLy.Sdt.Trim();
            existingManager.Email = string.IsNullOrWhiteSpace(nguoiQuanLy.Email) ? null : nguoiQuanLy.Email.Trim();
            existingManager.ThongTinNganHang.SoTaiKhoan = string.IsNullOrWhiteSpace(nguoiQuanLy.ThongTinNganHang?.SoTaiKhoan) ? null : nguoiQuanLy.ThongTinNganHang!.SoTaiKhoan!.Trim();
            existingManager.ThongTinNganHang.ChuTaiKhoan = string.IsNullOrWhiteSpace(nguoiQuanLy.ThongTinNganHang?.ChuTaiKhoan) ? null : nguoiQuanLy.ThongTinNganHang!.ChuTaiKhoan!.Trim();

            await _quanLyRepo.UpdateAsync(id, existingManager);
            return NoContent();
        }
    }
}
