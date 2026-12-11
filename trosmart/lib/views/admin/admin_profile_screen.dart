import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/nguoi_quan_ly.dart';
import '../../services/nguoi_quan_ly_service.dart';
import '../../shared/app_colors.dart';
import '../../widgets/common/change_password_dialog.dart';

class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final NguoiQuanLyService _service = NguoiQuanLyService();
  bool _isLoading = true;
  bool _isSaving = false;
  NguoiQuanLy? _currentProfile;
  List<Map<String, dynamic>> _banks = [];

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  final TextEditingController _bankNameController = TextEditingController();
  final TextEditingController _bankAccountController = TextEditingController();
  final TextEditingController _accountHolderController = TextEditingController();

  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _bankNameController.dispose();
    _bankAccountController.dispose();
    _accountHolderController.dispose();
    super.dispose();
  }

  void _applyProfile(NguoiQuanLy profile) {
    _currentProfile = profile;
    _nameController.text = profile.hoTen;
    _phoneController.text = profile.sdt ?? '';
    _emailController.text = profile.email ?? '';
    _bankNameController.text = profile.tenNganHang ?? '';
    _bankAccountController.text = profile.soTaiKhoan ?? '';
    _accountHolderController.text = profile.chuTaiKhoan ?? '';
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final maQuanLy = prefs.getInt('ma_quan_ly') ?? 1;

      final results = await Future.wait([
        _service.getAdminProfile(maQuanLy),
        _service.getBanks(),
      ]);

      final profile = results[0] as NguoiQuanLy;
      final banks = results[1] as List<Map<String, dynamic>>;

      if (!mounted) return;
      setState(() {
        _banks = banks;
        _applyProfile(profile);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Lỗi tải dữ liệu: ${e.toString().replaceFirst('Exception: ', '')}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _saveProfile({bool clearBank = false}) async {
    if (_currentProfile == null) return;
    if (!clearBank && !_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final updatedProfile = NguoiQuanLy(
      maQuanLy: _currentProfile!.maQuanLy,
      hoTen: _nameController.text.trim(),
      sdt: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      tenNganHang: clearBank ? null : _bankNameController.text.trim(),
      soTaiKhoan: clearBank ? null : _bankAccountController.text.trim(),
      chuTaiKhoan: clearBank ? null : _accountHolderController.text.trim(),
    );

    try {
      final success = await _service.updateAdminProfile(updatedProfile);
      if (success && mounted) {
        if (clearBank) {
          _bankNameController.clear();
          _bankAccountController.clear();
          _accountHolderController.clear();
        }
        setState(() {
          _currentProfile = updatedProfile;
          _isEditing = false;
          _isSaving = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(clearBank
                ? 'Đã xóa thông tin tài khoản ngân hàng!'
                : 'Đã lưu thông tin hồ sơ!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi khi lưu: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGray,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'Hồ sơ của tôi',
          style: GoogleFonts.inter(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Tải lại',
            icon: const Icon(Icons.refresh, color: Color(0xFF6D28D9)),
            onPressed: _loadProfile,
          ),
          if (_isEditing)
            IconButton(
              tooltip: 'Hủy',
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () {
                setState(() {
                  if (_currentProfile != null) _applyProfile(_currentProfile!);
                  _isEditing = false;
                });
              },
            ),
          IconButton(
            tooltip: _isEditing ? 'Lưu' : 'Chỉnh sửa',
            icon: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    _isEditing ? Icons.save : Icons.edit,
                    color: const Color(0xFF6D28D9),
                  ),
            onPressed: _isSaving
                ? null
                : () {
                    if (_isEditing) {
                      _saveProfile();
                    } else {
                      setState(() => _isEditing = true);
                    }
                  },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadProfile,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24.0),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: CircleAvatar(
                              radius: 48,
                              backgroundColor: const Color(0xFFF3E8FF),
                              child: Text(
                                _nameController.text.isNotEmpty
                                    ? _nameController.text[0].toUpperCase()
                                    : 'A',
                                style: const TextStyle(
                                  fontSize: 34,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF6D28D9),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),
                          Text(
                            'Thông tin cá nhân',
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _nameController,
                            label: 'Họ và tên',
                            icon: Icons.person_outline,
                            enabled: _isEditing,
                            requiredField: true,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _phoneController,
                            label: 'Số điện thoại',
                            icon: Icons.phone_outlined,
                            enabled: _isEditing,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _emailController,
                            label: 'Email',
                            icon: Icons.email_outlined,
                            enabled: _isEditing,
                          ),
                          const SizedBox(height: 32),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        'Tài khoản nhận tiền',
                                        style: GoogleFonts.inter(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(Icons.account_balance,
                                        color: Colors.green, size: 20),
                                  ],
                                ),
                              ),
                              if (_bankNameController.text.isNotEmpty ||
                                  _bankAccountController.text.isNotEmpty)
                                TextButton.icon(
                                  onPressed: _isSaving
                                      ? null
                                      : () => _saveProfile(clearBank: true),
                                  icon: const Icon(Icons.delete_outline,
                                      size: 18, color: Colors.red),
                                  label: const Text(
                                    'Xóa NH',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Dùng để nhận tiền phòng từ khách thuê qua VietQR',
                            style: GoogleFonts.inter(
                                fontSize: 13, color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          if (_isEditing && _banks.isNotEmpty)
                            DropdownButtonFormField<String>(
                              isExpanded: true,
                              value: _banks.any((b) =>
                                      b['tenNganHang'] ==
                                      _bankNameController.text)
                                  ? _bankNameController.text
                                  : null,
                              decoration: _inputDecoration(
                                'Chọn ngân hàng gợi ý',
                                Icons.account_balance_outlined,
                                true,
                              ),
                              items: _banks
                                  .map((b) => DropdownMenuItem<String>(
                                        value: b['tenNganHang'] as String?,
                                        child: Text(
                                          '${b['tenVietTat'] ?? ''} - ${b['tenNganHang'] ?? ''}',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _bankNameController.text = val);
                                }
                              },
                            ),
                          if (_isEditing && _banks.isNotEmpty)
                            const SizedBox(height: 12),
                          _buildTextField(
                            controller: _bankNameController,
                            label: 'Ngân hàng',
                            icon: Icons.account_balance_outlined,
                            enabled: _isEditing,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _bankAccountController,
                            label: 'Số tài khoản',
                            icon: Icons.numbers_outlined,
                            enabled: _isEditing,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _accountHolderController,
                            label: 'Tên chủ tài khoản',
                            icon: Icons.badge_outlined,
                            enabled: _isEditing,
                          ),
                          const SizedBox(height: 28),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  showChangePasswordDialog(context),
                              icon: const Icon(Icons.lock_reset,
                                  color: Color(0xFF6D28D9)),
                              label: const Text(
                                'Đổi mật khẩu tài khoản',
                                style: TextStyle(
                                  color: Color(0xFF6D28D9),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Color(0xFFB794F4)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  InputDecoration _inputDecoration(
      String label, IconData icon, bool enabled) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.inter(color: Colors.grey.shade600),
      prefixIcon:
          Icon(icon, color: enabled ? const Color(0xFF6D28D9) : Colors.grey),
      filled: true,
      fillColor: enabled ? Colors.white : Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF6D28D9), width: 2),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool enabled,
    bool requiredField = false,
  }) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      style: GoogleFonts.inter(
        color: enabled ? Colors.black : Colors.grey.shade700,
        fontWeight: FontWeight.w500,
      ),
      decoration: _inputDecoration(label, icon, enabled),
      validator: requiredField
          ? (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Vui lòng nhập $label';
              }
              return null;
            }
          : null,
    );
  }
}
