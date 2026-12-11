import 'dart:convert';

import 'package:http/http.dart' as http;

import '../logic/auth/auth_service.dart';
import '../models/admin/phong_view_model.dart';
import '../shared/api_constants.dart';

class ElasticSearchResponse {
  final String source;
  final int tookMs;
  final int total;
  final List<PhongViewModel> items;

  const ElasticSearchResponse({
    required this.source,
    required this.tookMs,
    required this.total,
    required this.items,
  });
}

class RecommendationResponse {
  final String source;
  final int maKhach;
  final List<PhongViewModel> items;

  const RecommendationResponse({
    required this.source,
    required this.maKhach,
    required this.items,
  });
}

class SearchRecommendationService {
  final AuthService _authService = AuthService();

  Future<Map<String, String>> _getHeaders({bool isJson = false}) async {
    final token = await _authService.getToken();
    return {
      if (isJson) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// Tìm kiếm phòng trống qua Elasticsearch (kèm fallback ở Backend)
  Future<ElasticSearchResponse> searchRooms({
    String? keyword,
    double? minPrice,
    double? maxPrice,
    bool onlyAvailable = true,
  }) async {
    final queryParameters = <String, String>{
      'onlyAvailable': onlyAvailable.toString(),
      if (keyword != null && keyword.trim().isNotEmpty)
        'keyword': keyword.trim(),
      if (minPrice != null) 'minPrice': minPrice.toInt().toString(),
      if (maxPrice != null) 'maxPrice': maxPrice.toInt().toString(),
    };

    final uri = Uri.parse('${ApiConstants.baseUrl}/search/phong/view')
        .replace(queryParameters: queryParameters);

    final response = await http.get(uri, headers: await _getHeaders());
    if (response.statusCode != 200) {
      throw Exception(
        'Không thể tìm kiếm phòng. '
        'Status: ${response.statusCode}, Body: ${response.body}',
      );
    }

    final Map<String, dynamic> body = jsonDecode(response.body);
    final List<dynamic> rawItems = (body['items'] as List<dynamic>?) ?? [];
    final items = rawItems
        .map((item) => PhongViewModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return ElasticSearchResponse(
      source: body['source']?.toString() ?? 'Elasticsearch',
      tookMs: (body['tookMs'] as num?)?.toInt() ?? 0,
      total: (body['total'] as num?)?.toInt() ?? items.length,
      items: items,
    );
  }

  /// Lấy danh sách phòng gợi ý từ Neo4j Graph cho khách thuê
  Future<RecommendationResponse> getRecommendations(int maKhach) async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}/search/recommendations/$maKhach/view',
    );

    final response = await http.get(uri, headers: await _getHeaders());
    if (response.statusCode != 200) {
      throw Exception(
        'Không thể tải gợi ý phòng. '
        'Status: ${response.statusCode}, Body: ${response.body}',
      );
    }

    final Map<String, dynamic> body = jsonDecode(response.body);
    final List<dynamic> rawItems = (body['items'] as List<dynamic>?) ?? [];
    final items = rawItems
        .map((item) => PhongViewModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return RecommendationResponse(
      source: body['source']?.toString() ?? 'Neo4j',
      maKhach: (body['maKhach'] as num?)?.toInt() ?? maKhach,
      items: items,
    );
  }

  /// Ghi nhận quan hệ [:XEM] lên Neo4j khi khách mở chi tiết phòng
  Future<void> recordRoomView({
    required int maKhach,
    required int maPhong,
  }) async {
    try {
      final uri = Uri.parse('${ApiConstants.baseUrl}/search/view');
      await http.post(
        uri,
        headers: await _getHeaders(isJson: true),
        body: jsonEncode({
          'maKhach': maKhach,
          'maPhong': maPhong,
        }),
      );
    } catch (_) {
      // Không làm gián đoạn luồng xem chi tiết phòng nếu Neo4j/mạng tạm thời lỗi
    }
  }
}
