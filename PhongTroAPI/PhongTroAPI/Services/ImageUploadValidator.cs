using System;
using System.Collections.Generic;
using System.IO;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Http;

namespace PhongTroAPI.Services
{
    public static class ImageUploadValidator
    {
        public const long MaxFileSizeBytes = 10 * 1024 * 1024; // 10 MB

        private static readonly HashSet<string> AllowedExtensions = new(StringComparer.OrdinalIgnoreCase)
        {
            ".jpg", ".jpeg", ".png", ".gif", ".webp"
        };

        /// <summary>
        /// Validates that an uploaded file is a genuine image (.jpg, .jpeg, .png, .gif, .webp) within 10 MB.
        /// </summary>
        public static async Task<(bool IsValid, string Extension, string ErrorMessage)> ValidateAsync(IFormFile? file)
        {
            if (file == null || file.Length == 0)
            {
                return (false, string.Empty, "Tệp tải lên không hợp lệ hoặc đang trống.");
            }

            if (file.Length > MaxFileSizeBytes)
            {
                return (false, string.Empty, "Kích thước tệp ảnh tối đa là 10 MB.");
            }

            var extension = Path.GetExtension(file.FileName)?.ToLowerInvariant() ?? string.Empty;
            if (!AllowedExtensions.Contains(extension))
            {
                return (false, string.Empty, "Định dạng tệp không hợp lệ. Chỉ cho phép tệp ảnh (.jpg, .jpeg, .png, .gif, .webp).");
            }

            if (!string.IsNullOrWhiteSpace(file.ContentType) &&
                !file.ContentType.Equals("application/octet-stream", StringComparison.OrdinalIgnoreCase) &&
                !file.ContentType.StartsWith("image/", StringComparison.OrdinalIgnoreCase))
            {
                return (false, string.Empty, "Loại nội dung tệp không phải hình ảnh hợp lệ.");
            }

            var header = new byte[12];
            int bytesRead;
            await using (var stream = file.OpenReadStream())
            {
                bytesRead = await stream.ReadAsync(header, 0, header.Length);
            }

            if (!IsKnownImageSignature(header, bytesRead))
            {
                return (false, string.Empty, "Nội dung tệp không phải là ảnh hợp lệ (.jpg, .jpeg, .png, .gif, .webp).");
            }

            return (true, extension, string.Empty);
        }

        private static bool IsKnownImageSignature(byte[] header, int length)
        {
            var isJpeg = length >= 3 && header[0] == 0xFF && header[1] == 0xD8 && header[2] == 0xFF;
            var isPng = length >= 8 &&
                        header[0] == 0x89 && header[1] == 0x50 && header[2] == 0x4E && header[3] == 0x47 &&
                        header[4] == 0x0D && header[5] == 0x0A && header[6] == 0x1A && header[7] == 0x0A;
            var isGif = length >= 6 &&
                        header[0] == 0x47 && header[1] == 0x49 && header[2] == 0x46 && header[3] == 0x38 &&
                        (header[4] == 0x37 || header[4] == 0x39) && header[5] == 0x61;
            var isWebp = length >= 12 &&
                         header[0] == 0x52 && header[1] == 0x49 && header[2] == 0x46 && header[3] == 0x46 &&
                         header[8] == 0x57 && header[9] == 0x45 && header[10] == 0x42 && header[11] == 0x50;

            return isJpeg || isPng || isGif || isWebp;
        }
    }
}

