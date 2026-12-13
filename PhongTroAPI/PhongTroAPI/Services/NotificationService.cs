using System;
using System.Threading.Tasks;
using PhongTroAPI.Entities;
using PhongTroAPI.Repositories.Mongo;
using PhongTroAPI.Repositories.Redis;

namespace PhongTroAPI.Services
{
    /// <summary>
    /// Persists notifications to MongoDB so UI screens can query them reliably,
    /// and mirrors them into scoped Redis notification queues.
    /// </summary>
    public class NotificationService
    {
        private readonly ThongBaoRepository _thongBaoRepo;
        private readonly CounterRepository _counterRepo;
        private readonly NotificationRepository _notiRepo;

        public NotificationService(
            ThongBaoRepository thongBaoRepo,
            CounterRepository counterRepo,
            NotificationRepository notiRepo)
        {
            _thongBaoRepo = thongBaoRepo;
            _counterRepo = counterRepo;
            _notiRepo = notiRepo;
        }

        /// <summary>
        /// Assigns a sequential MaThongBao, saves the notification to MongoDB,
        /// and pushes it to Redis under the specified role scope ("admin" or "user").
        /// </summary>
        public async Task<ThongBao> SendAsync(ThongBao thongBao, int redisRecipientId, string? redisScope = null)
        {
            ArgumentNullException.ThrowIfNull(thongBao);
            if (redisRecipientId <= 0)
            {
                throw new ArgumentOutOfRangeException(nameof(redisRecipientId), "Recipient ID must be positive.");
            }

            thongBao.MaThongBao = await _counterRepo.GetNextSequenceValueAsync("thongbao_id");
            thongBao.NgayGui ??= DateTime.Now;
            thongBao.DaDoc ??= false;

            await _thongBaoRepo.CreateAsync(thongBao);
            await _notiRepo.AddNotificationAsync(redisRecipientId, thongBao, redisScope);
            return thongBao;
        }
    }
}

