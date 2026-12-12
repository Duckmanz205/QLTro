/// Chuẩn hóa danh sách tiện ích trả về từ API (hỗ trợ cả `String` và `Map` `{maTienIch, tenTienIch}`).
List<String> parseTienIchNames(dynamic raw) {
  if (raw is! List) return const [];

  final seen = <String>{};
  final result = <String>[];

  for (final item in raw) {
    final name = _extractTienIchName(item);
    if (name == null) continue;
    final key = name.toLowerCase();
    if (seen.add(key)) {
      result.add(name);
    }
  }

  return result;
}

String? _extractTienIchName(dynamic item) {
  if (item == null) return null;

  if (item is String) {
    final trimmed = item.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  if (item is Map) {
    final rawName =
        item['tenTienIch'] ?? item['TenTienIch'] ?? item['name'] ?? item['Name'];
    if (rawName != null) {
      final trimmed = rawName.toString().trim();
      if (trimmed.isNotEmpty) return trimmed;
    }

    // Fallback an toàn nếu server chưa kịp trả TenTienIch để tránh in nguyên Map thô `{maTienIch: 1, tenTienIch: }`.
    final rawId = item['maTienIch'] ?? item['MaTienIch'];
    if (rawId != null) {
      final idStr = rawId.toString().trim();
      if (idStr.isNotEmpty) return 'Tiện ích #$idStr';
    }
    return null;
  }

  final fallback = item.toString().trim();
  return fallback.isEmpty ? null : fallback;
}

