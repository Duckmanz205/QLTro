import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../services/backup_service.dart';

class AdSaoLuuDuLieu extends StatefulWidget {
  const AdSaoLuuDuLieu({super.key});

  @override
  State<AdSaoLuuDuLieu> createState() => _AdSaoLuuDuLieuState();
}

class _AdSaoLuuDuLieuState extends State<AdSaoLuuDuLieu> {
  static const Color _primaryColor = Color(0xFF7C53C7);
  static const Color _softBgColor = Color(0xFFF3EDFC);
  static const Color _borderColor = Color(0xFFE5E7EB);
  static const Color _textDark = Color(0xFF1F2937);
  static const Color _textMuted = Color(0xFF6B7280);

  final BackupService _service = BackupService();

  bool _isLoading = true;
  bool _isBusy = false;
  String? _error;
  BackupStatusData? _status;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    if (mounted) {
      setState(() {
        _isLoading = _status == null;
        _error = null;
      });
    }

    try {
      final data = await _service.getStatus();
      if (!mounted) return;
      setState(() {
        _status = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
      ),
    );
  }

  Future<void> _handleCreateBackup() async {
    setState(() => _isBusy = true);
    try {
      final created = await _service.createBackup();
      await _loadStatus();
      _showSnack(
        'Đã tạo bản sao lưu ${created.fileName} (${created.totalDocuments} bản ghi).',
      );
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _showRestoreDialog(BackupFileInfo backup) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Khôi phục toàn bộ dữ liệu',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: _textDark,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bản sao lưu: ${backup.fileName}',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _primaryColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Toàn bộ dữ liệu hiện tại của hệ thống sẽ được thay thế bằng bản sao lưu này. Hành động này không thể hoàn tác.',
              style: GoogleFonts.inter(
                fontSize: 12.5,
                color: const Color(0xFFB45309),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy', style: TextStyle(color: _textMuted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Xác nhận khôi phục'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isBusy = true);
    try {
      final result = await _service.restoreBackup(backup.fileName);
      await _loadStatus();
      _showSnack(
        'Đã khôi phục toàn bộ dữ liệu (${result.restoredDocuments} bản ghi).',
      );
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _handleDeleteBackup(BackupFileInfo backup) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Xóa bản sao lưu?'),
        content: Text('Bạn có chắc muốn xóa file ${backup.fileName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy', style: TextStyle(color: _textMuted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isBusy = true);
    try {
      await _service.deleteBackup(backup.fileName);
      await _loadStatus();
      _showSnack('Đã xóa bản sao lưu ${backup.fileName}.');
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: RefreshIndicator(
        onRefresh: _loadStatus,
        color: _primaryColor,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: _primaryColor))
            : _error != null && _status == null
                ? _buildErrorView()
                : _buildContent(),
      ),
    );
  }

  Widget _buildErrorView() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _borderColor),
          ),
          child: Column(
            children: [
              const Icon(Icons.cloud_off_rounded, size: 42, color: _primaryColor),
              const SizedBox(height: 12),
              Text(
                'Không tải được dữ liệu sao lưu',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _error ?? '',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(fontSize: 13, color: _textMuted),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadStatus,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    final status = _status!;
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderCard(status),
          const SizedBox(height: 20),
          Text(
            'DANH SÁCH BẢN SAO LƯU (${status.backups.length})',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: _textMuted,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 10),
          if (status.backups.isEmpty)
            _buildEmptyBackups()
          else
            ...status.backups.map(_buildBackupCard),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(BackupStatusData status) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _softBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.backup_rounded, color: _primaryColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sao lưu & Khôi phục dữ liệu',
                      style: GoogleFonts.inter(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Hệ thống hiện có ${status.totalDocuments} bản ghi',
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: _textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _isBusy ? null : _loadStatus,
                tooltip: 'Làm mới số liệu',
                icon: const Icon(Icons.refresh_rounded, color: _primaryColor),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _isBusy ? null : _handleCreateBackup,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              icon: _isBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.save_alt_rounded, size: 20),
              label: Text(
                _isBusy ? 'Đang xử lý...' : 'Tạo bản sao lưu mới',
                style: GoogleFonts.inter(fontSize: 14.5, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyBackups() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Text(
        'Chưa có bản sao lưu nào. Nhấn "Tạo bản sao lưu mới" ở trên để sao lưu toàn bộ dữ liệu.',
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(fontSize: 13, color: _textMuted),
      ),
    );
  }

  Widget _buildBackupCard(BackupFileInfo backup) {
    final timeStr = backup.createdAt != null
        ? DateFormat('dd/MM/yyyy HH:mm:ss').format(backup.createdAt!.toLocal())
        : 'Vừa tạo';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.description_outlined, color: _primaryColor, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  backup.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _textDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$timeStr • ${_formatBytes(backup.sizeBytes)} • ${backup.totalDocuments} bản ghi',
            style: GoogleFonts.inter(fontSize: 12, color: _textMuted),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isBusy ? null : () => _showRestoreDialog(backup),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _primaryColor,
                    side: const BorderSide(color: _primaryColor),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.restore_rounded, size: 18),
                  label: const Text('Khôi phục'),
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                onPressed: _isBusy ? null : () => _handleDeleteBackup(backup),
                tooltip: 'Xóa bản sao lưu',
                icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFDC2626)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
