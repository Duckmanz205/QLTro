using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.IdentityModel.Tokens;
using PhongTroAPI.DTOs;
using PhongTroAPI.Entities;
using PhongTroAPI.Repositories.Mongo;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using System.Threading.Tasks;
using System.Linq;
using System.Collections.Generic;
using System;
using System.Text.RegularExpressions;
using PhongTroAPI.Repositories.Redis;
using PhongTroAPI.Services;

namespace PhongTroAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class AuthController : ControllerBase
    {
        private static readonly Regex UsernameRegex = new(@"^[a-zA-Z0-9_]{3,50}$", RegexOptions.Compiled);
        private static readonly Regex PhoneRegex = new(@"^0\d{9,10}$", RegexOptions.Compiled);

        private readonly IConfiguration _config;
        private readonly TaiKhoanRepository _taiKhoanRepo;
        private readonly KhachThueRepository _khachThueRepo;
        private readonly NguoiQuanLyRepository _quanLyRepo;
        private readonly CounterRepository _counterRepo;
        private readonly SessionRepository _sessionRepo;
        private readonly GraphService _graphService;

        public AuthController(
            IConfiguration config,
            TaiKhoanRepository taiKhoanRepo,
            KhachThueRepository khachThueRepo,
            NguoiQuanLyRepository quanLyRepo,
            CounterRepository counterRepo,
            SessionRepository sessionRepo,
            GraphService graphService)
        {
            _config = config;
            _taiKhoanRepo = taiKhoanRepo;
            _khachThueRepo = khachThueRepo;
            _quanLyRepo = quanLyRepo;
            _counterRepo = counterRepo;
            _sessionRepo = sessionRepo;
            _graphService = graphService;
        }

        // ─────────────────────────────────────────────
        // POST /api/auth/register
        // ─────────────────────────────────────────────
        [HttpPost("register")]
        public async Task<IActionResult> Register([FromBody] RegisterRequest request)
        {
            if (!ModelState.IsValid)
                return BadRequest(ModelState);

            var tenDangNhap = request.TenDangNhap?.Trim() ?? string.Empty;
            if (!UsernameRegex.IsMatch(tenDangNhap))
            {
                return BadRequest(new
                {
                    message = "Tên đăng nhập phải từ 3–50 ký tự và chỉ được chứa chữ cái không dấu, số, dấu gạch dưới (_)"
                });
            }

            var hoTen = Regex.Replace(request.HoTen?.Trim() ?? string.Empty, @"\s+", " ");
            if (string.IsNullOrWhiteSpace(hoTen))
            {
                return BadRequest(new { message = "Họ tên là bắt buộc" });
            }

            var sdt = Regex.Replace(request.SDT ?? string.Empty, @"\s+", string.Empty);
            if (string.IsNullOrEmpty(sdt))
            {
                return BadRequest(new { message = "Số điện thoại là bắt buộc" });
            }
            if (!PhoneRegex.IsMatch(sdt))
            {
                return BadRequest(new { message = "Số điện thoại phải gồm 10–11 chữ số và bắt đầu bằng số 0" });
            }

            if (string.IsNullOrWhiteSpace(request.MatKhau) || request.MatKhau.Length < 6)
            {
                return BadRequest(new { message = "Mật khẩu phải có ít nhất 6 ký tự" });
            }

            var allTaiKhoans = await _taiKhoanRepo.GetAllAsync();
            if (allTaiKhoans.Any(t => t.TenDangNhap == tenDangNhap))
            {
                return BadRequest(new { message = "Tên đăng nhập đã được sử dụng" });
            }

            try
            {
                bool isManager = string.Equals(request.VaiTro, "QuanLy", StringComparison.OrdinalIgnoreCase);
                int? maKhach = null;
                int? maQuanLy = null;

                if (isManager)
                {
                    maQuanLy = await _counterRepo.GetNextSequenceValueAsync("nguoiquanly_id");
                    var newQuanLy = new NguoiQuanLy
                    {
                        MaQuanLy = maQuanLy.Value,
                        HoTen = hoTen,
                        Sdt = sdt,
                        TrangThai = "Đang hoạt động",
                        NgayTao = DateTime.Now
                    };
                    await _quanLyRepo.CreateAsync(newQuanLy);
                }
                else
                {
                    maKhach = await _counterRepo.GetNextSequenceValueAsync("khachthue_id");
                    var newKhach = new KhachThue
                    {
                        MaKhach = maKhach.Value,
                        HoTen = hoTen,
                        Sdt = sdt
                    };
                    await _khachThueRepo.CreateAsync(newKhach);
                    await _graphService.UpsertKhachThueNodeAsync(newKhach.MaKhach, newKhach.HoTen);
                }

                int maTaiKhoan = await _counterRepo.GetNextSequenceValueAsync("taikhoan_id");
                string finalizedRole = isManager ? "NguoiQuanLy" : "KhachThue";
                
                var newTaiKhoan = new TaiKhoan
                {
                    MaTaiKhoan = maTaiKhoan,
                    TenDangNhap = tenDangNhap,
                    MatKhau = request.MatKhau, // plain text
                    VaiTro = finalizedRole,
                    MaKhach = maKhach,
                    MaQuanLy = maQuanLy,
                    TrangThai = "Hoạt động",
                    NgayTao = DateTime.Now
                };

                await _taiKhoanRepo.CreateAsync(newTaiKhoan);

                var expiryDays = GetJwtExpiryDays();
                var token = GenerateJwtToken(maTaiKhoan, tenDangNhap,
                    finalizedRole, maKhach, maQuanLy, hoTen, expiryDays);

                // Lưu session vào Redis
                await _sessionRepo.SaveSessionAsync(token, maTaiKhoan, TimeSpan.FromDays(expiryDays));

                return Ok(new AuthResponse
                {
                    Token = token,
                    MaTaiKhoan = maTaiKhoan,
                    TenDangNhap = tenDangNhap,
                    HoTen = hoTen,
                    VaiTro = finalizedRole,
                    MaKhach = maKhach,
                    MaQuanLy = maQuanLy
                });
            }
            catch (Exception ex)
            {
                string friendlyMessage = "Đăng ký thất bại. Vui lòng thử lại.";
                return StatusCode(500, new { message = friendlyMessage, detail = ex.Message });
            }
        }

        // ─────────────────────────────────────────────
        // POST /api/auth/login
        // ─────────────────────────────────────────────
        [HttpPost("login")]
        public async Task<IActionResult> Login([FromBody] LoginRequest request)
        {
            if (!ModelState.IsValid)
                return BadRequest(ModelState);

            var allTaiKhoans = await _taiKhoanRepo.GetAllAsync();
            var taiKhoan = allTaiKhoans.FirstOrDefault(t => t.TenDangNhap == request.TenDangNhap.Trim());

            if (taiKhoan == null)
                return Unauthorized(new { message = "Tên đăng nhập hoặc mật khẩu không đúng" });

            if (request.MatKhau != taiKhoan.MatKhau)
                return Unauthorized(new { message = "Tên đăng nhập hoặc mật khẩu không đúng" });

            var trangThai = taiKhoan.TrangThai?.Trim();
            if (!string.IsNullOrWhiteSpace(trangThai) && 
                (trangThai.Contains("Khóa", StringComparison.OrdinalIgnoreCase) || 
                 trangThai.Contains("Khoa", StringComparison.OrdinalIgnoreCase) || 
                 trangThai.Equals("Locked", StringComparison.OrdinalIgnoreCase)))
            {
                return StatusCode(403, new { message = "Tài khoản đã bị khóa" });
            }

            string hoTen = taiKhoan.TenDangNhap;
            if (taiKhoan.MaKhach.HasValue)
            {
                var khach = await _khachThueRepo.GetByIdAsync(taiKhoan.MaKhach.Value);
                if (khach != null) hoTen = khach.HoTen;
            }
            else if (taiKhoan.MaQuanLy.HasValue)
            {
                var quanLy = await _quanLyRepo.GetByIdAsync(taiKhoan.MaQuanLy.Value);
                if (quanLy != null) hoTen = quanLy.HoTen;
            }

            var expiryDays = GetJwtExpiryDays();
            var token = GenerateJwtToken(
                taiKhoan.MaTaiKhoan,
                taiKhoan.TenDangNhap,
                taiKhoan.VaiTro,
                taiKhoan.MaKhach,
                taiKhoan.MaQuanLy,
                hoTen,
                expiryDays);
            
            // Lưu Session vào Redis
            await _sessionRepo.SaveSessionAsync(token, taiKhoan.MaTaiKhoan, TimeSpan.FromDays(expiryDays));

            return Ok(new AuthResponse
            {
                Token = token,
                MaTaiKhoan = taiKhoan.MaTaiKhoan,
                TenDangNhap = taiKhoan.TenDangNhap,
                HoTen = hoTen,
                VaiTro = taiKhoan.VaiTro,
                MaKhach = taiKhoan.MaKhach,
                MaQuanLy = taiKhoan.MaQuanLy
            });
        }

        private int GetJwtExpiryDays() =>
            int.TryParse(_config["JwtSettings:ExpiryDays"], out var d) && d > 0 ? d : 7;

        // ─────────────────────────────────────────────
        // Hàm tạo JWT token
        // ─────────────────────────────────────────────
        private string GenerateJwtToken(int maTaiKhoan, string tenDangNhap,
            string vaiTro, int? maKhach, int? maQuanLy, string hoTen, int expiryDays)
        {
            var secretKey = _config["JwtSettings:SecretKey"]!;
            var issuer = _config["JwtSettings:Issuer"]!;
            var audience = _config["JwtSettings:Audience"]!;

            var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(secretKey));
            var creds = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

            var claims = new List<Claim>
            {
                new Claim("MaTaiKhoan", maTaiKhoan.ToString()),
                new Claim(ClaimTypes.Name, tenDangNhap),
                new Claim(ClaimTypes.Role, vaiTro ?? ""),
                new Claim("HoTen", hoTen ?? ""),
                new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString())
            };

            if (maKhach.HasValue)
                claims.Add(new Claim("MaKhach", maKhach.Value.ToString()));

            if (maQuanLy.HasValue)
                claims.Add(new Claim("MaQuanLy", maQuanLy.Value.ToString()));

            var token = new JwtSecurityToken(
                issuer: issuer,
                audience: audience,
                claims: claims,
                expires: DateTime.UtcNow.AddDays(expiryDays),
                signingCredentials: creds
            );

            return new JwtSecurityTokenHandler().WriteToken(token);
        }

        // ─────────────────────────────────────────────
        // POST /api/auth/forgot-password
        // ─────────────────────────────────────────────
        [HttpPost("forgot-password")]
        public async Task<IActionResult> ForgotPassword([FromBody] ForgotPasswordRequest request)
        {
            if (!ModelState.IsValid)
                return BadRequest(ModelState);

            var allTaiKhoans = await _taiKhoanRepo.GetAllAsync();
            var taiKhoan = allTaiKhoans.FirstOrDefault(t => t.TenDangNhap == request.TenDangNhap.Trim());

            if (taiKhoan == null)
                return BadRequest(new { message = "Tên đăng nhập không tồn tại trong hệ thống" });

            taiKhoan.MatKhau = request.NewPassword;
            await _taiKhoanRepo.UpdateAsync(taiKhoan.MaTaiKhoan, taiKhoan);

            return Ok(new { message = "Đặt lại mật khẩu thành công" });
        }

        // ─────────────────────────────────────────────
        // POST /api/auth/change-password
        // ─────────────────────────────────────────────
        [HttpPost("change-password")]
        [Authorize]
        public async Task<IActionResult> ChangePassword([FromBody] ChangePasswordRequest request)
        {
            if (!ModelState.IsValid)
                return BadRequest(ModelState);

            var maTaiKhoanClaim = User.FindFirst("MaTaiKhoan")?.Value;
            if (!int.TryParse(maTaiKhoanClaim, out int maTaiKhoan) || maTaiKhoan <= 0)
                return Unauthorized(new { message = "Phiên đăng nhập không hợp lệ." });

            var taiKhoan = await _taiKhoanRepo.GetByIdAsync(maTaiKhoan);
            if (taiKhoan == null)
                return NotFound(new { message = "Không tìm thấy tài khoản." });

            if (taiKhoan.MatKhau != request.MatKhauCu)
                return BadRequest(new { message = "Mật khẩu cũ không chính xác." });

            taiKhoan.MatKhau = request.MatKhauMoi;
            await _taiKhoanRepo.UpdateAsync(taiKhoan.MaTaiKhoan, taiKhoan);

            return Ok(new { message = "Đổi mật khẩu thành công." });
        }

        // ─────────────────────────────────────────────
        // POST /api/auth/logout
        // ─────────────────────────────────────────────
        [HttpPost("logout")]
        [Authorize]
        public async Task<IActionResult> Logout()
        {
            var authHeader = Request.Headers.Authorization.ToString();
            const string bearerPrefix = "Bearer ";
            var token = authHeader.StartsWith(bearerPrefix, StringComparison.OrdinalIgnoreCase)
                ? authHeader[bearerPrefix.Length..].Trim()
                : string.Empty;

            if (string.IsNullOrEmpty(token))
            {
                return Unauthorized(new { message = "Phiên đăng nhập không hợp lệ." });
            }

            await _sessionRepo.DeleteSessionAsync(token);
            return Ok(new { message = "Đăng xuất thành công." });
        }
    }
}
