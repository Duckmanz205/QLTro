using Nest;
using PhongTroAPI.DataAccess;
using PhongTroAPI.Entities.Search;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace PhongTroAPI.Repositories.Elastic
{
    public class SearchRepository
    {
        private readonly ElasticClient _client;

        public SearchRepository(ElasticDbContext context)
        {
            _client = context.Client;
        }

        public async Task IndexPhongAsync(PhongSearchDoc phong)
        {
            await _client.IndexAsync(phong, i => i
                .Index("phong_search")
                .Id(phong.Id.ToString())
            );
        }

        public async Task DeletePhongAsync(int maPhong)
        {
            await _client.DeleteAsync<PhongSearchDoc>(maPhong.ToString(), d => d.Index("phong_search"));
        }

        public async Task<List<PhongSearchDoc>> SearchPhongAsync(string? keyword, decimal? minPrice = null, decimal? maxPrice = null)
        {
            var response = await _client.SearchAsync<PhongSearchDoc>(s => s
                .Index("phong_search")
                .Query(q => q
                    .Bool(b => b
                        .Must(m =>
                            string.IsNullOrWhiteSpace(keyword)
                                ? m.MatchAll()
                                : m.MultiMatch(mm => mm
                                    .Fields(f => f.Field(p => p.TenPhong).Field(p => p.MoTa))
                                    .Query(keyword)
                                )
                        )
                        .Filter(f =>
                        {
                            var filters = new List<QueryContainer>();

                            if (minPrice.HasValue || maxPrice.HasValue)
                            {
                                filters.Add(f.Range(r => r
                                    .Field(p => p.GiaThue)
                                    .GreaterThanOrEquals(minPrice.HasValue ? (double)minPrice.Value : null)
                                    .LessThanOrEquals(maxPrice.HasValue ? (double)maxPrice.Value : null)
                                ));
                            }

                            return filters.Count > 0 ? f.Bool(bf => bf.Must(filters.ToArray())) : null;
                        })
                    )
                )
            );

            return response.Documents.ToList();
        }
    }
}
