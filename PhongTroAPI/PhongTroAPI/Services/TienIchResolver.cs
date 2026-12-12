using PhongTroAPI.Entities.Embedded;
using PhongTroAPI.Repositories.Mongo;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace PhongTroAPI.Services
{
    public static class TienIchResolver
    {
        public static async Task<Dictionary<int, string>> BuildNameLookupAsync(TienIchRepository repo)
        {
            var all = await repo.GetAllAsync();
            var map = new Dictionary<int, string>();
            foreach (var item in all)
            {
                if (!string.IsNullOrWhiteSpace(item.TenTienIch))
                {
                    map[item.MaTienIch] = item.TenTienIch.Trim();
                }
            }
            return map;
        }

        public static List<string> ResolveNames(
            IEnumerable<TienIchItem>? items,
            IReadOnlyDictionary<int, string> lookup)
        {
            if (items == null) return new List<string>();

            return items
                .Select(item => ResolveSingleName(item, lookup))
                .Where(name => !string.IsNullOrWhiteSpace(name))
                .Distinct(StringComparer.OrdinalIgnoreCase)
                .OrderBy(name => name)
                .ToList();
        }

        public static List<TienIchItem> ResolveItems(
            IEnumerable<TienIchItem>? items,
            IReadOnlyDictionary<int, string> lookup)
        {
            if (items == null) return new List<TienIchItem>();

            return items
                .Select(item => new TienIchItem
                {
                    MaTienIch = item.MaTienIch,
                    TenTienIch = ResolveSingleName(item, lookup)
                })
                .Where(item => !string.IsNullOrWhiteSpace(item.TenTienIch))
                .OrderBy(item => item.TenTienIch)
                .ToList();
        }

        private static string ResolveSingleName(
            TienIchItem? item,
            IReadOnlyDictionary<int, string> lookup)
        {
            if (item == null) return string.Empty;
            if (!string.IsNullOrWhiteSpace(item.TenTienIch))
            {
                return item.TenTienIch.Trim();
            }
            return lookup.TryGetValue(item.MaTienIch, out var name) ? name : string.Empty;
        }
    }
}

