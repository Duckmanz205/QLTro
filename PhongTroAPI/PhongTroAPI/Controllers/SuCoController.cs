using Microsoft.AspNetCore.Mvc;
using PhongTroAPI.Entities;
using PhongTroAPI.Repositories.Mongo;
using PhongTroAPI.Services;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System;
using System.IO;
using Microsoft.AspNetCore.Http;

namespace PhongTroAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class SuCoController : ControllerBase
    {
        private readonly SuCoRepository _suCoRepo;
        private readonly PhongRepository _phongRepo;
        private readonly CoSoRepository _coSoRepo;
        private readonly KhachThueRepository _khachRepo;
        private readonly CounterRepository _counterRepo;
        private readonly NotificationService _notificationService;

        public SuCoController(
            SuCoRepository suCoRepo,
            PhongRepository phongRepo,
            CoSoRepository coSoRepo,
            KhachThueRepository khachRepo,
            CounterRepository counterRepo,
            NotificationService notificationService)
        {
            _suCoRepo = suCoRepo;
            _phongRepo = phongRepo;
            _coSoRepo = coSoRepo;
            _khachRepo = khachRepo;
            _counterRepo = counterRepo;
            _notificationService = notificationService;
        }

        [HttpGet]
        public async Task<ActionResult<IEnumerable<SuCo>>> GetSuCos([FromQuery] int? maQuanLy)
        {
            var tatCaSuCo = await _suCoRepo.GetAllAsync();
            var tatCaPhong = await _phongRepo.GetAllAsync();
            var tatCaCoSo = await _coSoRepo.GetAllAsync();

            if (!maQuanLy.HasValue)
            {
                var maQuanLyClaim = User.FindFirst("MaQuanLy")?.Value;
                if (!string.IsNullOrEmpty(maQuanLyClaim) && int.TryParse(maQuanLyClaim, out int mqId))
                {
                    maQuanLy = mqId;
                }
            }

            var query = tatCaSuCo.AsQueryable();

            if (maQuanLy.HasValue)
            {
                var coSoIds = tatCaCoSo.Where(cs => cs.MaQuanLy == maQuanLy.Value).Select(cs => cs.MaCoSo).ToHashSet();
                var phongIds = tatCaPhong.Where(p => coSoIds.Contains(p.MaCoSo)).Select(p => p.MaPhong).ToHashSet();
                
                query = query.Where(s => phongIds.Contains(s.MaPhong));
            }

            return Ok(query.OrderByDescending(s => s.NgayBao).ToList());
        }

        [HttpGet("user/{maKhach}")]
        public async Task<ActionResult<IEnumerable<SuCo>>> GetSuCoForUser(int maKhach)
        {
            var allSuCo = await _suCoRepo.GetAllAsync();
            var results = allSuCo.Where(s => s.MaKhach == maKhach).OrderByDescending(s => s.NgayBao).ToList();
            return Ok(results);
        }

        [HttpGet("{id}")]
        public async Task<ActionResult<SuCo>> GetSuCo(int id)
        {
            var suCo = await _suCoRepo.GetByIdAsync(id);
            if (suCo == null) return NotFound();
            return suCo;
        }

        [HttpPost]
        public async Task<ActionResult<SuCo>> PostSuCo(SuCo suCo)
        {
            suCo.MaSuCo = await _counterRepo.GetNextSequenceValueAsync("suco_id");
            suCo.NgayBao = DateTime.Now;
            suCo.TrangThai = "Chờ xử lý";
            
            await _suCoRepo.CreateAsync(suCo);
            return CreatedAtAction("GetSuCo", new { id = suCo.MaSuCo }, suCo);
        }

        [HttpPut("{id}")]
        public async Task<IActionResult> UpdateSuCo(int id, [FromBody] SuCoUpdateDto dto)
        {
            var suCo = await _suCoRepo.GetByIdAsync(id);
            if (suCo == null) return NotFound("Không tìm thấy báo cáo sự cố");

            if (string.IsNullOrWhiteSpace(dto.TieuDe))
                return BadRequest("Tiêu đề sự cố không được để trống");

            if (!string.Equals(suCo.TrangThai, "Chờ xử lý", StringComparison.OrdinalIgnoreCase))
                return BadRequest("Chỉ có thể chỉnh sửa báo cáo khi đang ở trạng thái Chờ xử lý");

            suCo.TieuDe = dto.TieuDe.Trim();
            suCo.MoTa = dto.MoTa?.Trim();
            suCo.HinhAnh = dto.HinhAnh;

            await _suCoRepo.UpdateAsync(id, suCo);
            return Ok(suCo);
        }

        [HttpPut("{id}/status")]
        public async Task<IActionResult> UpdateSuCoStatus(int id, [FromBody] string trangThai)
        {
            if (string.IsNullOrWhiteSpace(trangThai))
                return BadRequest("Trạng thái mới không được để trống");

            var suCo = await _suCoRepo.GetByIdAsync(id);
            if (suCo == null) return NotFound();

            var normalizedStatus = trangThai.Trim();
            suCo.TrangThai = normalizedStatus;
            if (normalizedStatus == "Đã hoàn thành")
            {
                suCo.NgayXuLy = DateTime.Now;
            }

            await _suCoRepo.UpdateAsync(id, suCo);

            if (suCo.MaKhach > 0)
            {
                var phong = await _phongRepo.GetByIdAsync(suCo.MaPhong);
                var coSo = phong != null ? await _coSoRepo.GetByIdAsync(phong.MaCoSo) : null;

                var thongBao = new ThongBao
                {
                    MaKhach = suCo.MaKhach,
                    MaQuanLy = coSo?.MaQuanLy,
                    TieuDe = $"Cập nhật sự cố: {suCo.TieuDe}",
                    NoiDung = $"Sự cố '{suCo.TieuDe}' của bạn đã được Admin chuyển sang trạng thái: {normalizedStatus}.",
                    NgayGui = DateTime.Now,
                    DaDoc = false,
                };
                await _notificationService.SendAsync(thongBao, suCo.MaKhach, "user");
            }

            return NoContent();
        }

        [HttpPost("upload-image")]
        public async Task<IActionResult> UploadImage(IFormFile file)
        {
            var validation = await PhongTroAPI.Services.ImageUploadValidator.ValidateAsync(file);
            if (!validation.IsValid) return BadRequest(new { message = validation.ErrorMessage });

            var folder = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot", "uploads", "su_co");
            Directory.CreateDirectory(folder);

            var fileName = $"su_co_{DateTime.Now.Ticks}_{Guid.NewGuid():N}{validation.Extension}";
            var filePath = Path.Combine(folder, fileName);

            using (var stream = new FileStream(filePath, FileMode.Create))
            {
                await file.CopyToAsync(stream);
            }

            var imageUrl = $"{Request.Scheme}://{Request.Host}/uploads/su_co/{fileName}";
            return Ok(new { url = imageUrl });
        }

        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteSuCo(int id)
        {
            var suCo = await _suCoRepo.GetByIdAsync(id);
            if (suCo == null) return NotFound();

            await _suCoRepo.DeleteAsync(id);
            return NoContent();
        }
    }

    public class SuCoUpdateDto
    {
        public string TieuDe { get; set; } = string.Empty;
        public string? MoTa { get; set; }
        public string? HinhAnh { get; set; }
    }
}
