namespace PhongTroAPI.DTOs
{
    public class KyHopDongNangCaoDto
    {
        public int MaHopDong { get; set; }
        public string UrlChuKy { get; set; } = string.Empty;
        public string? UrlChuKySupabase { get => UrlChuKy; set => UrlChuKy = value ?? string.Empty; }
        public string DevicePublicKey { get; set; } = null!;
    }
}