using System.ComponentModel.DataAnnotations;

namespace PhongTroAPI.DTOs
{
    public class CoSoUpsertDto
    {
        [Required(ErrorMessage = "Tên cơ sở không được trống")]
        [StringLength(255, ErrorMessage = "Tên cơ sở tối đa 255 ký tự")]
        public string TenCoSo { get; set; } = string.Empty;

        [Required(ErrorMessage = "Địa chỉ không được trống")]
        [StringLength(500, ErrorMessage = "Địa chỉ tối đa 500 ký tự")]
        public string DiaChi { get; set; } = string.Empty;
        public string LoaiHinh { get; set; } = string.Empty;
        public string? MoTa { get; set; }
        public int? MaQuanLy { get; set; }
        public double? Latitude { get; set; }
        public double? Longitude { get; set; }

        public List<int> MaTienIchIds { get; set; } = new();
    }
}