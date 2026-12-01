using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using PhongTroAPI.DTOs;
using PhongTroAPI.Services;
using Microsoft.AspNetCore.Http;
using System.IO;
using System;

namespace PhongTroAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize]
    public class HopDongController : ControllerBase
    {
        private readonly HopDongService _hopDongService;

        public HopDongController(HopDongService hopDongService)
        {
            _hopDongService = hopDongService;
        }

        // GET: api/HopDong
        [HttpGet]
        public async Task<IActionResult> GetAll([FromQuery] int? maQuanLy)
        {
            var maQuanLyClaim = User.FindFirst("MaQuanLy")?.Value;
            var maKhachClaim = User.FindFirst("MaKhach")?.Value;

            if (int.TryParse(maQuanLyClaim, out int maQuanLyToken))
            {
                var data = await _hopDongService.GetAllHopDongAsync(maQuanLyToken);
                return Ok(data);
            }
            else if (int.TryParse(maKhachClaim, out int maKhachToken))
            {
                var data = (await _hopDongService.GetAllHopDongAsync(null))
                    .Where(hd => hd.MaKhach == maKhachToken)
                    .ToList();
                return Ok(data);
            }

            return Ok(new List<object>());
        }

        // GET: api/HopDong/5
        [HttpGet("{id}")]
        public async Task<IActionResult> GetById(int id)
        {
            var maQuanLyClaim = User.FindFirst("MaQuanLy")?.Value;
            if (int.TryParse(maQuanLyClaim, out int maQuanLy))
            {
                if (!await _hopDongService.VerifyOwnershipAsync(id, maQuanLy))
                {
                    return Forbid();
                }
            }

            var maKhachClaim = User.FindFirst("MaKhach")?.Value;
            if (int.TryParse(maKhachClaim, out int maKhach))
            {
                if (!await _hopDongService.VerifyCustomerOwnershipAsync(id, maKhach))
                {
                    return Forbid();
                }
            }

            var data = await _hopDongService.GetChiTietHopDongAsync(id);
            if (data == null) return NotFound("KhÃ´ng tÃ¬m tháº¥y há»£p Ä‘á»“ng!");
            return Ok(data);
        }

        // POST: api/HopDong & api/HopDong/create-nhap
        [HttpPost]
        [HttpPost("create-nhap")]
        public async Task<IActionResult> Create([FromBody] CreateHopDongDto dto)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            
            int? maQuanLy = null;
            var maQuanLyClaim = User.FindFirst("MaQuanLy")?.Value;
            if (int.TryParse(maQuanLyClaim, out int mqId))
            {
                maQuanLy = mqId;
            }

            var result = await _hopDongService.CreateHopDongAsync(dto, maQuanLy);
            if (result) return Ok(true);
            return BadRequest("KhÃ´ng thá»ƒ táº¡o há»£p Ä‘á»“ng nhÃ¡p. Vui lÃ²ng kiá»ƒm tra láº¡i mÃ£ phÃ²ng/mÃ£ khÃ¡ch.");
        }

        // PUT: api/HopDong/5
        [HttpPut("{id}")]
        public async Task<IActionResult> Update(int id, [FromBody] CreateHopDongDto dto)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);

            int? maQuanLy = null;
            var maQuanLyClaim = User.FindFirst("MaQuanLy")?.Value;
            if (int.TryParse(maQuanLyClaim, out int mqId))
            {
                maQuanLy = mqId;
            }

            try
            {
                var result = await _hopDongService.UpdateHopDongAsync(id, dto, maQuanLy);
                if (result) return Ok(true);
                return BadRequest("KhÃ´ng tÃ¬m tháº¥y há»£p Ä‘á»“ng Ä‘á»ƒ cáº­p nháº­t.");
            }
            catch (InvalidOperationException ex)
            {
                return BadRequest(ex.Message); // Tráº£ vá» thÃ´ng bÃ¡o lá»—i náº¿u há»£p Ä‘á»“ng Ä‘Ã£ kÃ½
            }
            catch (Exception ex)
            {
                return StatusCode(500, "Lá»—i server: " + ex.Message);
            }
        }

        //  DELETE: api/HopDong/5
       [HttpDelete("{id}")]
        public async Task<IActionResult> Delete(int id)
        {
            int? maQuanLy = null;
            var maQuanLyClaim = User.FindFirst("MaQuanLy")?.Value;
            if (int.TryParse(maQuanLyClaim, out int mqId))
            {
                maQuanLy = mqId;
            }

            try
            {
                var result = await _hopDongService.DeleteHopDongAsync(id, maQuanLy);
                if (result) return Ok(true);
                return BadRequest("KhÃ´ng thá»ƒ xÃ³a do dÃ­nh khÃ³a ngoáº¡i hoáº·c khÃ´ng tÃ¬m tháº¥y!");
            }
            catch (InvalidOperationException ex)
            {
                // Báº¯t Ä‘Ãºng lá»—i nghiá»‡p vá»¥ "Äang hiá»‡u lá»±c" vÃ  bÃ¡o vá» cho App
                return BadRequest(ex.Message); 
            }
            catch (Exception ex)
            {
                return StatusCode(500, "Lá»—i server: " + ex.Message);
            }
        }

        // POST: api/HopDong/5/ky (Giao thá»©c kÃ½ sá»‘ tá»« Ä‘iá»‡n thoáº¡i KhÃ¡ch)
        [HttpPost("{id}/ky")]
        public async Task<IActionResult> KyHopDong(int id, [FromBody] KyHopDongNangCaoDto dto)
        {
            if (id != dto.MaHopDong) return BadRequest("ID khÃ´ng khá»›p!");
            
            var maKhachClaim = User.FindFirst("MaKhach")?.Value;
            if (int.TryParse(maKhachClaim, out int maKhach))
            {
                if (!await _hopDongService.VerifyCustomerOwnershipAsync(id, maKhach))
                {
                    return Forbid();
                }
            }

            var result = await _hopDongService.KyHopDongNangCaoAsync(dto);
            if (result) return Ok(true);
            return BadRequest("KhÃ´ng thá»ƒ kÃ½ há»£p Ä‘á»“ng. CÃ³ thá»ƒ há»£p Ä‘á»“ng Ä‘Ã£ Ä‘Æ°á»£c kÃ½ trÆ°á»›c Ä‘Ã³!");
        }

        // POST: api/HopDong/5/gia-han
        [HttpPost("{id}/gia-han")]
        public async Task<IActionResult> GiaHan(int id, [FromBody] GiaHanHopDongDto dto)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);

            int? maQuanLy = null;
            var maQuanLyClaim = User.FindFirst("MaQuanLy")?.Value;
            if (int.TryParse(maQuanLyClaim, out int mqId))
            {
                maQuanLy = mqId;
            }

            var result = await _hopDongService.GiaHanHopDongAsync(id, dto, maQuanLy);
            if (result) return Ok(true);
            return BadRequest("Gia háº¡n tháº¥t báº¡i.");
        }

        // POST: api/HopDong/5/yeu-cau-gia-han
        [HttpPost("{id}/yeu-cau-gia-han")]
        public async Task<IActionResult> YeuCauGiaHan(int id)
        {
            int? maKhach = null;
            var maKhachClaim = User.FindFirst("MaKhach")?.Value;
            if (int.TryParse(maKhachClaim, out int mkId))
            {
                maKhach = mkId;
            }

            var result = await _hopDongService.YeuCauGiaHanAsync(id, maKhach);
            if (result) return Ok(true);
            return BadRequest("Gá»­i yÃªu cáº§u gia háº¡n tháº¥t báº¡i.");
        }

        // POST: api/HopDong/5/tu-choi-gia-han
        [HttpPost("{id}/tu-choi-gia-han")]
        public async Task<IActionResult> TuChoiGiaHan(int id)
        {
            int? maQuanLy = null;
            var maQuanLyClaim = User.FindFirst("MaQuanLy")?.Value;
            if (int.TryParse(maQuanLyClaim, out int mqId))
            {
                maQuanLy = mqId;
            }

            bool result = await _hopDongService.TuChoiGiaHanAsync(id, maQuanLy);
            if (result) return Ok(true);
            return BadRequest("Tá»« chá»‘i gia háº¡n tháº¥t báº¡i.");
        }

        // POST: api/HopDong/5/yeu-cau-ket-thuc-som (User gá»­i yÃªu cáº§u káº¿t thÃºc há»£p Ä‘á»“ng sá»›m)
        [HttpPost("{id}/yeu-cau-ket-thuc-som")]
        public async Task<IActionResult> YeuCauKetThucSom(int id, [FromBody] YeuCauKetThucSomDto dto)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);

            int? maKhach = null;
            var maKhachClaim = User.FindFirst("MaKhach")?.Value;
            if (int.TryParse(maKhachClaim, out int mkId))
            {
                maKhach = mkId;
            }

            bool result = await _hopDongService.YeuCauKetThucSomAsync(id, dto, maKhach);
            if (result) return Ok(true);
            return BadRequest("Gá»­i yÃªu cáº§u káº¿t thÃºc sá»›m tháº¥t báº¡i. Há»£p Ä‘á»“ng pháº£i Ä‘ang cÃ³ hiá»‡u lá»±c.");
        }

        // POST: api/HopDong/5/duyet-ket-thuc-som (Admin duyá»‡t yÃªu cáº§u káº¿t thÃºc sá»›m)
        [HttpPost("{id}/duyet-ket-thuc-som")]
        public async Task<IActionResult> DuyetKetThucSom(int id, [FromBody] DuyetKetThucSomDto dto)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);

            int? maQuanLy = null;
            var maQuanLyClaim = User.FindFirst("MaQuanLy")?.Value;
            if (int.TryParse(maQuanLyClaim, out int mqId))
            {
                maQuanLy = mqId;
            }

            bool result = await _hopDongService.DuyetKetThucSomAsync(id, dto, maQuanLy);
            if (result) return Ok(true);
            return BadRequest("Duyá»‡t káº¿t thÃºc sá»›m tháº¥t báº¡i.");
        }

        // POST: api/HopDong/5/tu-choi-ket-thuc-som (Admin tá»« chá»‘i yÃªu cáº§u káº¿t thÃºc sá»›m)
        [HttpPost("{id}/tu-choi-ket-thuc-som")]
        public async Task<IActionResult> TuChoiKetThucSom(int id)
        {
            int? maQuanLy = null;
            var maQuanLyClaim = User.FindFirst("MaQuanLy")?.Value;
            if (int.TryParse(maQuanLyClaim, out int mqId))
            {
                maQuanLy = mqId;
            }

            bool result = await _hopDongService.TuChoiKetThucSomAsync(id, maQuanLy);
            if (result) return Ok(true);
            return BadRequest("Tá»« chá»‘i yÃªu cáº§u káº¿t thÃºc sá»›m tháº¥t báº¡i.");
        }

        [HttpGet("{id}/export-pdf")]
        public async Task<IActionResult> ExportContractPdf(int id)
        {
            var maQuanLyClaim = User.FindFirst("MaQuanLy")?.Value;
            if (int.TryParse(maQuanLyClaim, out int maQuanLy))
            {
                if (!await _hopDongService.VerifyOwnershipAsync(id, maQuanLy))
                {
                    return Forbid();
                }
            }

            var maKhachClaim = User.FindFirst("MaKhach")?.Value;
            if (int.TryParse(maKhachClaim, out int maKhach))
            {
                if (!await _hopDongService.VerifyCustomerOwnershipAsync(id, maKhach))
                {
                    return Forbid();
                }
            }

            // 1. Láº¥y dá»¯ liá»‡u há»£p Ä‘á»“ng tá»« SQL Server ra
            var contract = await _hopDongService.GetByIdAsync(id);
            if (contract == null) return NotFound();

            // 2. Váº½ file hoáº·c Ä‘á»c file PDF máº«u Ä‘Ã£ sinh sáºµn tá»« thÆ° má»¥c wwroot/uploads
            byte[] pdfBytes = await _hopDongService.GeneratePdfBytesAsync(contract); 

            // 3. Báº¯n tráº£ vá» máº£ng byte dá»¯ liá»‡u thÃ´ kÃ¨m Ä‘á»‹nh dáº¡ng Content-Type chuáº©n PDF
            return File(pdfBytes, "application/pdf", $"HopDong_{id}.pdf");
        }

        [HttpPost("upload-file")]
        [AllowAnonymous]
        public async Task<IActionResult> UploadContractFile(IFormFile file)
        {
            if (file == null || file.Length == 0) return BadRequest("File khÃ´ng há»£p lá»‡");

            var folder = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot", "uploads", "contracts");
            Directory.CreateDirectory(folder);

            var extension = Path.GetExtension(file.FileName);
            var fileName = $"contract_{DateTime.Now.Ticks}_{Guid.NewGuid():N}{extension}";
            var filePath = Path.Combine(folder, fileName);

            using (var stream = new FileStream(filePath, FileMode.Create))
            {
                await file.CopyToAsync(stream);
            }

            var fileUrl = $"{Request.Scheme}://{Request.Host}/uploads/contracts/{fileName}";
            return Ok(new { url = fileUrl });
        }
    }
}