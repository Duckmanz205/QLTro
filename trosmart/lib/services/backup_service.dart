import 'dart:convert';

import 'package:http/http.dart' as http;

import '../logic/auth/auth_service.dart';
import '../shared/api_constants.dart';

class CollectionStat {
  final String name;
  final int count;

  const CollectionStat({
    required this.name,
    required this.count,
  });

  factory CollectionStat.fromJson(Map<String, dynamic> json) {
    return CollectionStat(
      name: json['name']?.toString() ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class BackupSnapshotItem {
  final String fileName;
  final String createdAt;
  final double sizeKb;
  final int collectionsCount;
  final int totalDocuments;

  const BackupSnapshotItem({
    required this.fileName,
    required this.createdAt,
    required this.sizeKb,
    required this.collectionsCount,
    required this.totalDocuments,
  });

  factory BackupSnapshotItem.fromJson(Map<String, dynamic> json) {
    return BackupSnapshotItem(
      fileName: json['fileName']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      sizeKb: (json['sizeKb'] as num?)?.toDouble() ?? 0,
      collectionsCount: (json['collectionsCount'] as num?)?.toInt() ?? 0,
      totalDocuments: (json['totalDocuments'] as num?)?.toInt() ?? 0,
    );
  }
}

class BackupOverview {
  final String databaseName;
  final int collectionsCount;
  final int totalDocuments;
  final List<CollectionStat> collections;
  final List<BackupSnapshotItem> backups;

  const BackupOverview({
    required this.databaseName,
    required this.collectionsCount,
    required this.totalDocuments,
    required this.collections,
    required this.backups,
  });

  factory BackupOverview.fromJson(Map<String, dynamic> json) {
    final rawCols = (json['collections'] as List<dynamic>?) ?? [];
    final rawBackups = (json['backups'] as List<dynamic>?) ?? [];

    return BackupOverview(
      databaseName: json['databaseName']?.toString() ?? 'TroSmartDB',
      collectionsCount: (json['collectionsCount'] as num?)?.toInt() ?? 0,
      totalDocuments: (json['totalDocuments'] as num?)?.toInt() ?? 0,
      collections: rawCols
          .map((e) => CollectionStat.fromJson(e as Map<String, dynamic>))
          .toList(),
      backups: rawBackups
          .map((e) => BackupSnapshotItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class BackupService {
  final AuthService _authService = AuthService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<BackupOverview> getOverview() async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/backup/list');
    final response = await http.get(uri, headers: await _getHeaders());

    if (response.statusCode != 200) {
      throw Exception(
        'Không thể tải danh sách sao lưu (${response.statusCode})',
      );
    }

    return BackupOverview.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<BackupSnapshotItem> createBackup() async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/backup/create');
    final response = await http.post(uri, headers: await _getHeaders());

    if (response.statusCode != 200) {
      throw Exception('Tạo bản sao lưu thất bại (${response.statusCode})');
    }

    return BackupSnapshotItem.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<Map<String, dynamic>> restoreBackup(String fileName) async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}/backup/restore/${Uri.encodeComponent(fileName)}',
    );
    final response = await http.post(uri, headers: await _getHeaders());

    if (response.statusCode != 200) {
      throw Exception('Khôi phục dữ liệu thất bại (${response.statusCode})');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<void> deleteBackup(String fileName) async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}/backup/${Uri.encodeComponent(fileName)}',
    );
    final response = await http.delete(uri, headers: await _getHeaders());

    if (response.statusCode != 200) {
      throw Exception('Xóa bản sao lưu thất bại (${response.statusCode})');
    }
  }
}
