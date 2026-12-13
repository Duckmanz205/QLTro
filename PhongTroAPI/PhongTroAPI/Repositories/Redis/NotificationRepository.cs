using PhongTroAPI.DataAccess;
using StackExchange.Redis;
using System.Collections.Generic;
using System.Threading.Tasks;
using System.Text.Encodings.Web;
using System.Text.Json;
using PhongTroAPI.Entities;

namespace PhongTroAPI.Repositories.Redis
{
    public class NotificationRepository
    {
        private readonly IDatabase _db;
        private static readonly JsonSerializerOptions _jsonOptions = new()
        {
            Encoder = JavaScriptEncoder.UnsafeRelaxedJsonEscaping
        };

        public NotificationRepository(RedisDbContext context)
        {
            _db = context.Database;
        }

        private static string BuildKey(int userId, string? scope) =>
            string.IsNullOrWhiteSpace(scope)
                ? $"notifications:{userId}"
                : $"notifications:{scope.Trim().ToLowerInvariant()}:{userId}";

        public async Task AddNotificationAsync(int userId, ThongBao thongBao, string? scope = null)
        {
            var json = JsonSerializer.Serialize(thongBao, _jsonOptions);
            await _db.ListLeftPushAsync(BuildKey(userId, scope), json);
            // Optionally set expiry or cap size
        }

        public async Task<List<ThongBao>> GetNotificationsAsync(int userId, string? scope = null)
        {
            var items = await _db.ListRangeAsync(BuildKey(userId, scope));
            var list = new List<ThongBao>();
            foreach (var item in items)
            {
                list.Add(JsonSerializer.Deserialize<ThongBao>(item!)!);
            }
            return list;
        }
    }
}
