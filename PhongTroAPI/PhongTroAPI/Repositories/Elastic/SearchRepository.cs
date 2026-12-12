using Nest;
using PhongTroAPI.DataAccess;
using PhongTroAPI.Entities.Search;
using PhongTroAPI.Services;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace PhongTroAPI.Repositories.Elastic
{
    public class ElasticSearchResult
    {
        public List<PhongSearchDoc> Documents { get; set; } = new();
        public long TookMs { get; set; }
    }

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

        public async Task DeletePhongByIdAsync(string id)
        {
            await _client.DeleteAsync<PhongSearchDoc>(id, d => d.Index("phong_search"));
        }

        public async Task<List<string>> GetAllPhongIdsAsync()
        {
            var response = await _client.SearchAsync<PhongSearchDoc>(s => s
                .Index("phong_search")
                .Size(10000)
                .Source(false)
                .Query(q => q.MatchAll())
            );

            if (!response.IsValid)
            {
                return new List<string>();
            }

            return response.Hits.Select(h => h.Id).ToList();
        }

        public async Task<ElasticSearchResult> SearchPhongWithMetaAsync(
            string? keyword,
            decimal? minPrice = null,
            decimal? maxPrice = null,
            bool onlyAvailable = true)
        {
            var response = await _client.SearchAsync<PhongSearchDoc>(s => s
                .Index("phong_search")
                .Size(100)
                .Query(q => q
                    .Bool(b => b
                        .Must(m =>
                        {
                            if (string.IsNullOrWhiteSpace(keyword))
                            {
                                return m.MatchAll();
                            }

                            var trimmed = keyword.Trim();
                            var asciiKeyword = VietnameseTextHelper.NormalizeForSearch(trimmed);

                            return m.Bool(kb => kb
                                .MinimumShouldMatch(1)
                                .Should(
                                    sh => sh.MultiMatch(mm => mm
                                        .Fields(f => f
                                            .Field(p => p.TenPhong, 3.0)
                                            .Field(p => p.TenCoSo, 2.5)
                                            .Field(p => p.TenTienIches, 1.5)
                                            .Field(p => p.DiaChi, 1.5)
                                            .Field(p => p.MoTa, 1.0))
                                        .Query(trimmed)
                                        .Operator(Operator.And)
                                        .Fuzziness(Fuzziness.Auto)
                                    ),
                                    sh => string.IsNullOrEmpty(asciiKeyword)
                                        ? null
                                        : sh.MultiMatch(mm => mm
                                            .Fields(f => f
                                                .Field(p => p.TenPhongKhongDau, 3.0)
                                                .Field(p => p.TenCoSoKhongDau, 2.5)
                                                .Field(p => p.TenTienIchesKhongDau, 1.5)
                                                .Field(p => p.DiaChiKhongDau, 1.5)
                                                .Field(p => p.MoTaKhongDau, 1.0))
                                            .Query(asciiKeyword)
                                            .Operator(Operator.And)
                                            .Fuzziness(Fuzziness.Auto)
                                        ),
                                    sh => string.IsNullOrEmpty(asciiKeyword)
                                        ? null
                                        : sh.MultiMatch(mm => mm
                                            .Fields(f => f
                                                .Field(p => p.TenPhongKhongDau, 3.0)
                                                .Field(p => p.TenCoSoKhongDau, 2.5)
                                                .Field(p => p.TenTienIchesKhongDau, 1.5)
                                                .Field(p => p.DiaChiKhongDau, 1.5)
                                                .Field(p => p.MoTaKhongDau, 1.0))
                                            .Query(asciiKeyword)
                                            .Type(TextQueryType.CrossFields)
                                            .Operator(Operator.And)
                                        )
                                )
                            );
                        })
                        .Filter(f =>
                        {
                            var filters = new List<QueryContainer>();

                            if (onlyAvailable)
                            {
                                filters.Add(f.Term(t => t.Field(p => p.TrangThai).Value(1)));
                            }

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

            if (!response.IsValid)
            {
                throw new InvalidOperationException($"Elasticsearch search failed: {response.DebugInformation}");
            }

            return new ElasticSearchResult
            {
                Documents = response.Documents.ToList(),
                TookMs = response.Took
            };
        }

        public async Task<List<PhongSearchDoc>> SearchPhongAsync(string? keyword, decimal? minPrice = null, decimal? maxPrice = null)
        {
            var result = await SearchPhongWithMetaAsync(keyword, minPrice, maxPrice, onlyAvailable: false);
            return result.Documents;
        }
    }
}
