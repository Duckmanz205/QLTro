using PhongTroAPI.Repositories.Neo4j;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace PhongTroAPI.Services
{
    public class GraphService
    {
        private readonly GraphRepository _graphRepo;

        public GraphService(GraphRepository graphRepo)
        {
            _graphRepo = graphRepo;
        }

        public async Task<List<string>> GetRecommendationsAsync(int maKhach)
        {
            return await _graphRepo.GetRecommendationsAsync(maKhach);
        }

        public async Task AddViewRelationAsync(int maKhach, int maPhong)
        {
            await _graphRepo.AddViewRelationAsync(maKhach, maPhong);
        }

        public async Task AddRentRelationAsync(int maKhach, int maPhong)
        {
            await _graphRepo.AddRentRelationAsync(maKhach, maPhong);
        }

        public async Task UpsertPhongNodeAsync(int maPhong, decimal giaThue, double? dienTich, string? soPhong = null)
        {
            await _graphRepo.UpsertPhongNodeAsync(maPhong, giaThue, dienTich, soPhong);
        }

        public async Task DeletePhongNodeAsync(int maPhong)
        {
            await _graphRepo.DeletePhongNodeAsync(maPhong);
        }

        public async Task UpsertKhachThueNodeAsync(int maKhach, string? hoTen)
        {
            await _graphRepo.UpsertKhachThueNodeAsync(maKhach, hoTen);
        }

        public async Task DeleteKhachThueNodeAsync(int maKhach)
        {
            await _graphRepo.DeleteKhachThueNodeAsync(maKhach);
        }
    }
}
