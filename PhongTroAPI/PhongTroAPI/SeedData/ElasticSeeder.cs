using System.Collections.Generic;
using System.Threading.Tasks;
using System.Linq;
using PhongTroAPI.Repositories.Elastic;
using PhongTroAPI.Repositories.Mongo;
using PhongTroAPI.Services;

namespace PhongTroAPI.SeedData
{
    public class ElasticSeeder
    {
        private readonly PhongRepository _phongRepo;
        private readonly CoSoRepository _coSoRepo;
        private readonly SyncService _syncService;
        private readonly SearchRepository _searchRepo;

        public ElasticSeeder(PhongRepository phongRepo, CoSoRepository coSoRepo, SyncService syncService, SearchRepository searchRepo)
        {
            _phongRepo = phongRepo;
            _coSoRepo = coSoRepo;
            _syncService = syncService;
            _searchRepo = searchRepo;
        }

        public async Task SeedAsync()
        {
            var phongs = await _phongRepo.GetAllAsync() ?? new List<PhongTroAPI.Entities.Phong>();
            var validIds = new HashSet<string>(phongs.Select(p => p.MaPhong.ToString()));
            var tienIchLookup = await _syncService.BuildTienIchLookupAsync();

            foreach (var phong in phongs)
            {
                var coso = await _coSoRepo.GetByIdAsync(phong.MaCoSo);
                if (coso != null)
                {
                    await _syncService.SyncPhongToElasticAsync(phong, coso, tienIchLookup);
                }
            }

            var existingEsIds = await _searchRepo.GetAllPhongIdsAsync();
            foreach (var esId in existingEsIds)
            {
                if (!validIds.Contains(esId))
                {
                    await _searchRepo.DeletePhongByIdAsync(esId);
                }
            }
        }
    }
}
