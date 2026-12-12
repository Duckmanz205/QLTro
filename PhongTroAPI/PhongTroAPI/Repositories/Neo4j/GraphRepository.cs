using Neo4j.Driver;
using PhongTroAPI.DataAccess;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace PhongTroAPI.Repositories.Neo4j
{
    public class GraphRepository
    {
        private readonly Neo4jDbContext _context;

        public GraphRepository(Neo4jDbContext context)
        {
            _context = context;
        }

        public async Task<List<string>> GetRecommendationsAsync(int maKhach)
        {
            await using var session = _context.GetAsyncSession();
            var query = @"
                MATCH (k:KhachThue {id: $maKhach})-[:XEM]->(p:Phong)<-[:XEM]-(other:KhachThue)
                MATCH (other)-[:XEM]->(rec:Phong)
                WHERE NOT (k)-[:XEM]->(rec)
                RETURN DISTINCT rec.id AS recommendedId
                LIMIT 5";
                
            var result = await session.RunAsync(query, new { maKhach });
            var recommendations = new List<string>();
            
            await foreach (var record in result)
            {
                var val = record["recommendedId"];
                if (val != null)
                {
                    recommendations.Add(val.ToString()!);
                }
            }

            // Fallback gợi ý phòng phổ biến nếu khách chưa xem phòng nào
            if (recommendations.Count == 0)
            {
                var fallbackQuery = @"
                    MATCH (p:Phong)
                    OPTIONAL MATCH (p)<-[:XEM]-(k:KhachThue)
                    RETURN p.id AS recommendedId, count(k) AS views
                    ORDER BY views DESC
                    LIMIT 5";
                var fallbackResult = await session.RunAsync(fallbackQuery);
                await foreach (var record in fallbackResult)
                {
                    var val = record["recommendedId"];
                    if (val != null)
                    {
                        recommendations.Add(val.ToString()!);
                    }
                }
            }

            return recommendations;
        }

        public async Task AddViewRelationAsync(int maKhach, int maPhong)
        {
            try
            {
                await using var session = _context.GetAsyncSession();
                var query = @"
                    MERGE (k:KhachThue {id: $maKhach})
                    MERGE (p:Phong {id: $maPhong})
                    MERGE (k)-[:XEM]->(p)";
                await session.RunAsync(query, new { maKhach, maPhong });
            }
            catch
            {
                // Tránh gián đoạn luồng chính nếu Neo4j chưa sẵn sàng
            }
        }

        public async Task AddRentRelationAsync(int maKhach, int maPhong)
        {
            try
            {
                await using var session = _context.GetAsyncSession();
                var query = @"
                    MERGE (k:KhachThue {id: $maKhach})
                    MERGE (p:Phong {id: $maPhong})
                    MERGE (k)-[:THUE]->(p)";
                await session.RunAsync(query, new { maKhach, maPhong });
            }
            catch
            {
                // Tránh gián đoạn luồng chính nếu Neo4j chưa sẵn sàng
            }
        }

        public async Task UpsertPhongNodeAsync(int maPhong, decimal giaThue, double? dienTich, string? soPhong = null)
        {
            try
            {
                await using var session = _context.GetAsyncSession();
                var query = @"
                    MERGE (p:Phong {id: $id})
                    SET p.soPhong = $soPhong, p.giaThue = $gia, p.dienTich = $dienTich";
                await session.RunAsync(query, new { id = maPhong, soPhong = soPhong ?? "", gia = (double)giaThue, dienTich = dienTich ?? 0.0 });
            }
            catch
            {
                // Tránh gián đoạn luồng chính nếu Neo4j chưa sẵn sàng
            }
        }

        public async Task DeletePhongNodeAsync(int maPhong)
        {
            try
            {
                await using var session = _context.GetAsyncSession();
                var query = @"
                    MATCH (p:Phong {id: $id})
                    DETACH DELETE p";
                await session.RunAsync(query, new { id = maPhong });
            }
            catch
            {
                // Tránh gián đoạn luồng chính nếu Neo4j chưa sẵn sàng
            }
        }

        public async Task UpsertKhachThueNodeAsync(int maKhach, string? hoTen)
        {
            try
            {
                await using var session = _context.GetAsyncSession();
                var query = @"
                    MERGE (k:KhachThue {id: $id})
                    SET k.hoTen = $name";
                await session.RunAsync(query, new { id = maKhach, name = hoTen ?? "" });
            }
            catch
            {
                // Tránh gián đoạn luồng chính nếu Neo4j chưa sẵn sàng
            }
        }

        public async Task DeleteKhachThueNodeAsync(int maKhach)
        {
            try
            {
                await using var session = _context.GetAsyncSession();
                var query = @"
                    MATCH (k:KhachThue {id: $id})
                    DETACH DELETE k";
                await session.RunAsync(query, new { id = maKhach });
            }
            catch
            {
                // Tránh gián đoạn luồng chính nếu Neo4j chưa sẵn sàng
            }
        }
    }
}
