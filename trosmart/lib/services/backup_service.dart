import 'dart:convert';

import 'package:http/http.dart' as http;

import '../logic/auth/auth_service.dart';
import '../shared/api_constants.dart';

class BackupFileInfo {
  final String fileName;
  final DateTime? createdAt;
  final int sizeBytes;
  final int totalDocuments;

  const BackupFileInfo({
    required this.fileName,
    required this.createdAt,
    required this.sizeBytes,
    required this.totalDocuments,
  });

  factory BackupFileInfo.fromJson(Map<String, dynamic> json) {
    final rawDate = json['createdAt']?.toString();
    return BackupFileInfo(
      fileName: json['fileName']?.toString() ?? '',
      createdAt: rawDate != null ? DateTime.tryParse(rawDate) : null,
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      totalDocuments: (json['totalDocuments'] as num?)?.toInt() ?? 0,
    );
  }
}

class BackupStatusData {
  final int totalDocuments;
  final List<BackupFileInfo> backups;

  const BackupStatusData({
    required this.totalDocuments,
    required this.backups,
  });

  factory BackupStatusData.fromJson(Map<String, dynamic> json) {
    final rawBackups = (json['backups'] as List<dynamic>?) ?? [];
    return BackupStatusData(
      totalDocuments: (json['totalDocuments'] as num?)?.toInt() ?? 0,
      backups: rawBackups
          .map((e) => BackupFileInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class BackupRestoreResult {
  final String fileName;
  final int restoredDocuments;

  const BackupRestoreResult({
    required this.fileName,
    required this.restoredDocuments,
  });

  factory BackupRestoreResult.fromJson(Map<String, dynamic> json) {
    return BackupRestoreResult(
      fileName: json['fileName']?.toString() ?? '',
      restoredDocuments: (json['restoredDocuments'] as num?)?.toInt() ?? 0,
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

  String _extractError(http.Response response, String fallback) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded['message'] != null) {
        return decoded['message'].toString();
      }
    } catch (_) {}
    return '$fallback (HTTP ${response.statusCode})';
  }

  Future<BackupStatusData> getStatus() async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/backup/status');
    final response = await http.get(uri, headers: await _getHeaders());
    if (response.statusCode != 200) {
      throw Exception(_extractError(response, 'Không tải được trạng thái sao lưu'));
    }
    return BackupStatusData.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<BackupFileInfo> createBackup() async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/backup/create');
    final response = await http.post(uri, headers: await _getHeaders());
    if (response.statusCode != 200) {
      throw Exception(_extractError(response, 'Tạo bản sao lưu thất bại'));
    }
    return BackupFileInfo.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<BackupRestoreResult> restoreBackup(String fileName) async {
    final encodedName = Uri.encodeComponent(fileName);
    final uri = Uri.parse('${ApiConstants.baseUrl}/backup/restore/$encodedName');

    final response = await http.post(uri, headers: await _getHeaders());
    if (response.statusCode != 200) {
      throw Exception(_extractError(response, 'Khôi phục dữ liệu thất bại'));
    }
    return BackupRestoreResult.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> deleteBackup(String fileName) async {
    final encodedName = Uri.encodeComponent(fileName);
    final uri = Uri.parse('${ApiConstants.baseUrl}/backup/$encodedName');
    final response = await http.delete(uri, headers: await _getHeaders());
    if (response.statusCode != 200) {
      throw Exception(_extractError(response, 'Xóa bản sao lưu thất bại'));
    }
  }
}
