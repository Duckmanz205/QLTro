import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../models/ho_so_model.dart';
import '../../services/ho_so_service.dart';
import '../../shared/app_colors.dart';

class AdQLHoSo extends StatefulWidget {
  const AdQLHoSo({super.key});

  @override
  State<AdQLHoSo> createState() => _AdQLHoSoState();
}

class _AdQLHoSoState extends State<AdQLHoSo> {
  final HoSoService _hoSoService = HoSoService();
  final TextEditingController _searchController = TextEditingController();

  List<HoSoModel> _allProfiles = [];
  List<HoSoModel> _filteredProfiles = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfiles();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProfiles() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final list = await _hoSoService.getAllKhachThue();
      if (!mounted) return;
      setState(() {
        _allProfiles = list;
        _applyFilter(_searchController.text);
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

  void _applyFilter(String query) {
    final q = query.trim().toLowerCase();
    setState(() {
      if (q.isEmpty) {
        _filteredProfiles = List.from(_allProfiles);
      } else {
        _filteredProfiles = _allProfiles.where((p) {
          return p.hoTen.toLowerCase().contains(q) ||
              (p.sdt?.toLowerCase().contains(q) ?? false) ||
              (p.cccd?.toLowerCase().contains(q) ?? false) ||
              (p.email?.toLowerCase().contains(q) ?? false);
        }).toList();
      }
    });
  }

  Future<void> _openCreateOrEditDialog({HoSoModel? existing}) async {
    final isEdit = existing != null;
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.hoTen ?? '');
    final phoneCtrl = TextEditingController(text: existing?.sdt ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final cccdCtrl = TextEditingController(text: existing?.cccd ?? '');
    final addressCtrl =
        TextEditingController(text: existing?.diaChiThuongTru ?? '');
    String? gender = (existing?.gioiTinh == 'Nam' ||
            existing?.gioiTinh == 'Nữ' ||
            existing?.gioiTinh == 'Khác')
        ? existing?.gioiTinh
        : null;
    String status = existing?.trangThai ?? 'Hoạt động';
    bool isSaving = false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Text(
                isEdit ? 'Sửa hồ sơ khách thuê' : 'Thêm hồ sơ khách thuê',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              content: SizedBox(
                width: 440,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Họ và tên *',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Vui lòng nhập họ tên'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Số điện thoại',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: cccdCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Số CCCD / CMND',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: gender,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Giới tính',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'Nam', child: Text('Nam')),
                            DropdownMenuItem(value: 'Nữ', child: Text('Nữ')),
                            DropdownMenuItem(
                                value: 'Khác', child: Text('Khác')),
                          ],
                          onChanged: (v) => setDialogState(() => gender = v),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: addressCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Địa chỉ thường trú',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: (status == 'Hoạt động' ||
                                  status == 'Đang ở' ||
                                  status == 'Đã rời đi')
                              ? status
                              : 'Hoạt động',
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Trạng thái',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                                value: 'Hoạt động', child: Text('Hoạt động')),
                            DropdownMenuItem(
                                value: 'Đang ở', child: Text('Đang ở')),
                            DropdownMenuItem(
                                value: 'Đã rời đi', child: Text('Đã rời đi')),
                          ],
                          onChanged: (v) {
                            if (v != null) setDialogState(() => status = v);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      isSaving ? null : () => Navigator.pop(dialogCtx, false),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setDialogState(() => isSaving = true);
                          try {
                            final model = HoSoModel(
                              maHoSo: existing?.maHoSo ?? 0,
                              hoTen: nameCtrl.text.trim(),
                              sdt: phoneCtrl.text.trim(),
                              email: emailCtrl.text.trim(),
                              cccd: cccdCtrl.text.trim(),
                              gioiTinh: gender,
                              diaChiThuongTru: addressCtrl.text.trim(),
                              trangThai: status,
                              ngaySinh: existing?.ngaySinh,
                              ngayCapCccd: existing?.ngayCapCccd,
                              noiCapCccd: existing?.noiCapCccd,
                            );

                            if (isEdit) {
                              await _hoSoService.updateKhachThue(model);
                            } else {
                              await _hoSoService.createKhachThue(model);
                            }

                            if (!dialogCtx.mounted) return;
                            Navigator.pop(dialogCtx, true);
                          } catch (e) {
                            setDialogState(() => isSaving = false);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(e
                                      .toString()
                                      .replaceFirst('Exception: ', '')),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C53C7),
                    foregroundColor: Colors.white,
                  ),
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : Text(isEdit ? 'Lưu' : 'Thêm mới'),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved == true) {
      await _loadProfiles();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEdit
                ? 'Đã cập nhật hồ sơ khách thuê!'
                : 'Đã thêm hồ sơ khách thuê mới!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _confirmDelete(HoSoModel profile) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa hồ sơ'),
        content: Text(
          'Bạn có chắc chắn muốn xóa hồ sơ của "${profile.hoTen}" (Mã #${profile.maHoSo})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _hoSoService.deleteKhachThue(profile.maHoSo);
      await _loadProfiles();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã xóa hồ sơ khách thuê!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGray,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateOrEditDialog(),
        backgroundColor: const Color(0xFF7C53C7),
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text('Thêm hồ sơ', style: TextStyle(color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hồ sơ Khách thuê',
                        style: GoogleFonts.inter(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1F2937),
                        ),
                      ),
                      Text(
                        'Tổng cộng ${_allProfiles.length} hồ sơ khách thuê',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Làm mới',
                  onPressed: _loadProfiles,
                  icon: const Icon(Icons.refresh, color: Color(0xFF7C53C7)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _searchController,
              onChanged: _applyFilter,
              decoration: InputDecoration(
                hintText: 'Tìm theo tên, SĐT, CCCD, Email...',
                prefixIcon: const Icon(LucideIcons.search, size: 18),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(_error!,
                                  style: const TextStyle(color: Colors.red)),
                              const SizedBox(height: 8),
                              ElevatedButton(
                                onPressed: _loadProfiles,
                                child: const Text('Thử lại'),
                              ),
                            ],
                          ),
                        )
                      : _filteredProfiles.isEmpty
                          ? const Center(
                              child: Text('Không tìm thấy hồ sơ khách thuê nào.'),
                            )
                          : RefreshIndicator(
                              onRefresh: _loadProfiles,
                              child: ListView.separated(
                                itemCount: _filteredProfiles.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final p = _filteredProfiles[index];
                                  return _buildProfileCard(p);
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(HoSoModel p) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFFF3EDFC),
            child: Text(
              p.hoTen.isNotEmpty ? p.hoTen[0].toUpperCase() : 'K',
              style: const TextStyle(
                color: Color(0xFF7C53C7),
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.hoTen.isNotEmpty ? p.hoTen : 'Chưa cập nhật tên',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDFA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '#${p.maHoSo} • ${p.trangThai ?? 'Hoạt động'}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF0D9488),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'SĐT: ${p.sdt ?? 'Chưa cập nhật'}  •  CCCD: ${p.cccd ?? 'Chưa cập nhật'}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                if (p.email != null && p.email!.isNotEmpty)
                  Text(
                    'Email: ${p.email}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Sửa hồ sơ',
            icon: const Icon(Icons.edit_outlined, color: Color(0xFF7C53C7)),
            onPressed: () => _openCreateOrEditDialog(existing: p),
          ),
          IconButton(
            tooltip: 'Xóa hồ sơ',
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _confirmDelete(p),
          ),
        ],
      ),
    );
  }
}

