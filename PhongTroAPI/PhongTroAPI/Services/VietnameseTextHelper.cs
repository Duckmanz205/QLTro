using System.Globalization;
using System.Text;

namespace PhongTroAPI.Services
{
    /// <summary>
    /// Chuẩn hóa văn bản tiếng Việt phục vụ lập chỉ mục và truy vấn tìm kiếm không dấu.
    /// </summary>
    public static class VietnameseTextHelper
    {
        public static string NormalizeForSearch(string? input)
        {
            if (string.IsNullOrWhiteSpace(input)) return string.Empty;

            var trimmed = input.Trim()
                .Replace('đ', 'd')
                .Replace('Đ', 'D');

            var decomposed = trimmed.Normalize(NormalizationForm.FormD);
            var sb = new StringBuilder(decomposed.Length);
            bool previousWasSpace = false;

            foreach (var ch in decomposed)
            {
                if (CharUnicodeInfo.GetUnicodeCategory(ch) == UnicodeCategory.NonSpacingMark)
                {
                    continue;
                }

                if (char.IsWhiteSpace(ch))
                {
                    if (!previousWasSpace)
                    {
                        sb.Append(' ');
                        previousWasSpace = true;
                    }
                    continue;
                }

                sb.Append(char.ToLowerInvariant(ch));
                previousWasSpace = false;
            }

            return sb.ToString().Normalize(NormalizationForm.FormC).Trim();
        }
    }
}

