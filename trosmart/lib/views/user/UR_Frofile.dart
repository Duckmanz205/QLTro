import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trosmart/logic/auth/auth_service.dart';
import 'package:trosmart/models/ho_so_model.dart';
import 'package:trosmart/services/ho_so_service.dart';
import 'package:trosmart/shared/app_theme.dart';
import 'package:trosmart/views/auth/login_screen.dart';
import 'package:trosmart/widgets/common/change_password_dialog.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final HoSoService _hoSoService = HoSoService();

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isEditingProfile = false;
  bool _hasNoProfile = false;
  String? _loadError;

  HoSoModel? _profile;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _cccdController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cccdDateController = TextEditingController();
  final TextEditingController _cccdPlaceController = TextEditingController();

  String? _selectedGender;

  bool pushNotification = true;
  bool paymentReminder = true;
  bool maintenanceAlert = false;
  bool newMessages = true;
  bool contractReminder = true;
  bool biometricAuth = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _cccdController.dispose();
    _dobController.dispose();
    _addressController.dispose();
    _cccdDateController.dispose();
    _cccdPlaceController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    await _loadSettings();
    await _loadProfile();
  }

  Future<String> _settingsKey(String suffix) async {
    final maTk = await AuthService().getMaTaiKhoan() ?? 0;
    return 'profile_pref_${maTk}_$suffix';
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final kPush = await _settingsKey('push');
    final kPay = await _settingsKey('pay');
    final kMaint = await _settingsKey('maint');
    final kMsg = await _settingsKey('msg');
    final kContract = await _settingsKey('contract');
    final kBio = await _settingsKey('bio');

    setState(() {
      pushNotification = prefs.getBool(kPush) ?? true;
      paymentReminder = prefs.getBool(kPay) ?? true;
      maintenanceAlert = prefs.getBool(kMaint) ?? false;
      newMessages = prefs.getBool(kMsg) ?? true;
      contractReminder = prefs.getBool(kContract) ?? true;
      biometricAuth = prefs.getBool(kBio) ?? false;
    });
  }

  Future<void> _saveSetting(String suffix, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _settingsKey(suffix);
    await prefs.setBool(key, value);
  }

  void _applyProfileToControllers(HoSoModel? p) {
    _profile = p;
    _nameController.text = p?.hoTen ?? '';
    _phoneController.text = p?.sdt ?? '';
    _emailController.text = p?.email ?? '';
    _cccdController.text = p?.cccd ?? '';
    _dobController.text = p?.ngaySinh ?? '';
    _addressController.text = p?.diaChiThuongTru ?? '';
    _cccdDateController.text = p?.ngayCapCccd ?? '';
    _cccdPlaceController.text = p?.noiCapCccd ?? '';
    final g = p?.gioiTinh;
    _selectedGender =
        (g == 'Nam' || g == 'Nữ' || g == 'Khác') ? g : null;
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
      _hasNoProfile = false;
    });

    try {
      final loaded = await _hoSoService.getMyProfile();
      await AuthService().updateLocalProfileDisplay(
        hoTen: loaded.hoTen,
        email: loaded.email,
        maKhach: loaded.maHoSo,
      );
      if (!mounted) return;
      setState(() {
        _applyProfileToControllers(loaded);
        _isLoading = false;
      });
    } on HoSoNotFoundException {
      if (!mounted) return;
      setState(() {
        _applyProfileToControllers(null);
        _hasNoProfile = true;
        _isEditingProfile = true;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Họ và tên không được để trống'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final payload = HoSoModel(
        maHoSo: _profile?.maHoSo ?? 0,
        hoTen: _nameController.text.trim(),
        sdt: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        cccd: _cccdController.text.trim(),
        ngaySinh: _dobController.text.trim(),
        gioiTinh: _selectedGender,
        diaChiThuongTru: _addressController.text.trim(),
        ngayCapCccd: _cccdDateController.text.trim(),
        noiCapCccd: _cccdPlaceController.text.trim(),
      );

      final HoSoModel saved = _hasNoProfile
          ? await _hoSoService.createMyProfile(payload)
          : await _hoSoService.updateMyProfile(payload);

      if (!mounted) return;
      setState(() {
        _applyProfileToControllers(saved);
        _hasNoProfile = false;
        _isEditingProfile = false;
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_hasNoProfile
              ? 'Đã tạo hồ sơ cá nhân thành công!'
              : 'Đã cập nhật thông tin cá nhân!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _confirmAndDeleteProfile() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Xóa hồ sơ cá nhân?'),
        content: const Text(
          'Hồ sơ cá nhân của bạn sẽ bị xóa khỏi hệ thống (chỉ thực hiện được khi bạn không có hợp đồng thuê hiệu lực). Bạn có chắc chắn muốn xóa?',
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
            child: const Text('Xóa hồ sơ'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isSaving = true);
    try {
      await _hoSoService.deleteMyProfile();
      if (!mounted) return;
      setState(() {
        _applyProfileToControllers(null);
        _hasNoProfile = true;
        _isEditingProfile = true;
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã xóa hồ sơ cá nhân.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _pickDate(TextEditingController controller) async {
    DateTime initial = DateTime(2000, 1, 1);
    if (controller.text.isNotEmpty) {
      final parsed = DateTime.tryParse(controller.text);
      if (parsed != null) initial = parsed;
    }
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      controller.text =
          '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFB794F4)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: RefreshIndicator(
        onRefresh: _loadProfile,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                children: [
                  if (_loadError != null) _buildErrorBanner(),
                  _buildProfileSummary(),
                  const SizedBox(height: 32),
                  _buildPersonalInfoForm(),
                  const Divider(
                      height: 48, color: Color(0xFFF3F4F6), thickness: 1),
                  _buildNotificationSettings(),
                  const Divider(
                      height: 48, color: Color(0xFFF3F4F6), thickness: 1),
                  _buildSecuritySettings(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _loadError!,
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
          ),
          TextButton(
            onPressed: _loadProfile,
            child: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSummary() {
    final displayName =
        _nameController.text.isNotEmpty ? _nameController.text : 'Khách thuê';
    final displayPhone = _phoneController.text.isNotEmpty
        ? _phoneController.text
        : 'Chưa cập nhật SĐT';

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Hồ Sơ Cá Nhân",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            IconButton(
              tooltip: 'Tải lại hồ sơ',
              onPressed: _loadProfile,
              icon: const Icon(Icons.refresh, color: Color(0xFF0D9488)),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Stack(
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: const Color(0xFF14B8A6),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 15,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                displayName.isNotEmpty ? displayName[0].toUpperCase() : "K",
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: _hasNoProfile
                      ? Colors.orange
                      : const Color(0xFF14B8A6),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          displayName,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          displayPhone,
          style: const TextStyle(fontSize: 14, color: Color(0xFF718096)),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: _hasNoProfile
                ? const Color(0xFFFFFBEB)
                : const Color(0xFFF0FDFA),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _hasNoProfile
                  ? const Color(0xFFFDE68A)
                  : const Color(0xFF99F6E4),
            ),
          ),
          child: Text(
            _hasNoProfile
                ? "Chưa có hồ sơ - Hãy tạo mới bên dưới"
                : (_profile?.trangThai?.isNotEmpty == true
                    ? _profile!.trangThai!
                    : "Người thuê"),
            style: TextStyle(
              color: _hasNoProfile
                  ? const Color(0xFFD97706)
                  : const Color(0xFF0D9488),
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalInfoForm() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _hasNoProfile ? "Tạo hồ sơ mới" : "Thông tin cá nhân",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            if (!_hasNoProfile)
              Row(
                children: [
                  TextButton(
                    onPressed: () {
                      setState(() {
                        if (_isEditingProfile) {
                          _applyProfileToControllers(_profile);
                        }
                        _isEditingProfile = !_isEditingProfile;
                      });
                    },
                    child: Text(
                      _isEditingProfile ? "Hủy" : "Chỉnh sửa",
                      style: const TextStyle(
                          fontSize: 13, color: Color(0xFF0D9488)),
                    ),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 16),
        _buildTextField(
          "HỌ VÀ TÊN *",
          _nameController,
          enabled: _isEditingProfile,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          "SỐ ĐIỆN THOẠI",
          _phoneController,
          enabled: _isEditingProfile,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          "EMAIL",
          _emailController,
          enabled: _isEditingProfile,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildDateField("NGÀY SINH", _dobController),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildGenderDropdown(),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildTextField(
          "ĐỊA CHỈ THƯỜNG TRÚ",
          _addressController,
          enabled: _isEditingProfile,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          "SỐ CCCD / CMND",
          _cccdController,
          enabled: _isEditingProfile,
          isVerified:
              !_hasNoProfile && _cccdController.text.trim().isNotEmpty,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildDateField("NGÀY CẤP CCCD", _cccdDateController),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTextField(
                "NƠI CẤP CCCD",
                _cccdPlaceController,
                enabled: _isEditingProfile,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (_isEditingProfile)
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB794F4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 3,
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      _hasNoProfile ? "Tạo Hồ Sơ Cá Nhân" : "Lưu Thay Đổi",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        if (!_hasNoProfile) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: _isSaving ? null : _confirmAndDeleteProfile,
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              label: const Text(
                'Xóa hồ sơ cá nhân',
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFFCA5A5)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDateField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Color(0xFF718096),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: _isEditingProfile ? () => _pickDate(controller) : null,
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: _isEditingProfile ? Colors.white : const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _isEditingProfile
                    ? const Color(0xFFB794F4)
                    : const Color(0xFFE5E7EB),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    controller.text.isNotEmpty
                        ? controller.text
                        : "Chưa cập nhật",
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                ),
                if (_isEditingProfile)
                  const Icon(Icons.calendar_today,
                      size: 16, color: Color(0xFF718096)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenderDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "GIỚI TÍNH",
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Color(0xFF718096),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: _isEditingProfile ? Colors.white : const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isEditingProfile
                  ? const Color(0xFFB794F4)
                  : const Color(0xFFE5E7EB),
            ),
          ),
          child: _isEditingProfile
              ? DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedGender,
                    hint: const Text("Chọn",
                        style: TextStyle(fontSize: 14, color: Colors.grey)),
                    items: const [
                      DropdownMenuItem(value: 'Nam', child: Text('Nam')),
                      DropdownMenuItem(value: 'Nữ', child: Text('Nữ')),
                      DropdownMenuItem(value: 'Khác', child: Text('Khác')),
                    ],
                    onChanged: (val) => setState(() => _selectedGender = val),
                  ),
                )
              : Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _selectedGender ?? "Chưa cập nhật",
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool enabled = false,
    bool isVerified = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Color(0xFF718096),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          constraints: const BoxConstraints(minHeight: 50),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: enabled ? Colors.white : const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: enabled
                  ? const Color(0xFFB794F4)
                  : const Color(0xFFE5E7EB),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: enabled
                    ? TextField(
                        controller: controller,
                        keyboardType: keyboardType,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF1F2937),
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      )
                    : Text(
                        controller.text.isNotEmpty
                            ? controller.text
                            : "Chưa cập nhật",
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF1F2937),
                        ),
                      ),
              ),
              if (isVerified && !enabled)
                const Text(
                  "Đã xác thực",
                  style: TextStyle(
                    fontSize: 10,
                    color: Color(0xFF0D9488),
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationSettings() {
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDFA),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.notifications_none,
                color: Color(0xFF0D9488),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              "Cài Đặt Thông Báo",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _buildSwitchTile(
          "Thông báo đẩy",
          "Nhận thông báo trên điện thoại",
          pushNotification,
          (val) {
            setState(() => pushNotification = val);
            _saveSetting('push', val);
          },
        ),
        _buildSwitchTile(
          "Nhắc nhở thanh toán",
          "Thông báo hóa đơn đến hạn",
          paymentReminder,
          (val) {
            setState(() => paymentReminder = val);
            _saveSetting('pay', val);
          },
        ),
        _buildSwitchTile(
          "Cảnh báo bảo trì",
          "Lịch bảo trì và sửa chữa",
          maintenanceAlert,
          (val) {
            setState(() => maintenanceAlert = val);
            _saveSetting('maint', val);
          },
        ),
        _buildSwitchTile(
          "Tin nhắn mới",
          "Thông báo từ chủ nhà",
          newMessages,
          (val) {
            setState(() => newMessages = val);
            _saveSetting('msg', val);
          },
        ),
        _buildSwitchTile(
          "Hợp đồng sắp hết hạn",
          "Nhắc nhở gia hạn hợp đồng",
          contractReminder,
          (val) {
            setState(() => contractReminder = val);
            _saveSetting('contract', val);
          },
        ),
      ],
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF718096),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: const Color(0xFFB794F4),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFE5E7EB),
          ),
        ],
      ),
    );
  }

  Widget _buildSecuritySettings() {
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDFA),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.security,
                color: Color(0xFF0D9488),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              "Bảo Mật",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildActionTile(
          "Đổi mật khẩu",
          Icons.chevron_right,
          onTap: () => showChangePasswordDialog(context),
        ),
        const SizedBox(height: 12),
        Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Xác thực sinh trắc học",
                style: TextStyle(fontSize: 14, color: Color(0xFF374151)),
              ),
              Switch(
                value: biometricAuth,
                onChanged: (val) {
                  setState(() => biometricAuth = val);
                  _saveSetting('bio', val);
                },
                activeColor: Colors.white,
                activeTrackColor: const Color(0xFFB794F4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: () async {
              await AuthService().logout();
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF9FAFB),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: const BorderSide(color: Color(0xFFE5E7EB)),
              elevation: 0,
            ),
            child: const Text(
              'Đăng xuất',
              style: TextStyle(
                color: AppTheme.textDark,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildActionTile(String title, IconData icon, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 14, color: Color(0xFF374151)),
            ),
            Icon(icon, size: 20, color: const Color(0xFF718096)),
          ],
        ),
      ),
    );
  }
}
