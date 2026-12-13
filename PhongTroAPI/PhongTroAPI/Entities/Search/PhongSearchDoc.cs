using System.Collections.Generic;

namespace PhongTroAPI.Entities.Search
{
    public class PhongSearchDoc
    {
        public int Id { get; set; }
        public string TenPhong { get; set; } = null!;
        public string TenCoSo { get; set; } = string.Empty;
        public string DiaChi { get; set; } = string.Empty;
        public decimal GiaThue { get; set; }
        public decimal DienTich { get; set; }
        public int SoNguoiToiDa { get; set; }
        public string? MoTa { get; set; }
        public int TrangThai { get; set; }
        public int MaCoSo { get; set; }
        public List<int> TienIch { get; set; } = new List<int>();
        public List<string> TenTienIches { get; set; } = new List<string>();
        public string TenPhongKhongDau { get; set; } = string.Empty;
        public string TenCoSoKhongDau { get; set; } = string.Empty;
        public string DiaChiKhongDau { get; set; } = string.Empty;
        public string MoTaKhongDau { get; set; } = string.Empty;
        public string TenTienIchesKhongDau { get; set; } = string.Empty;
    }
}
