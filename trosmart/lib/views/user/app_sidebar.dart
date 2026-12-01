import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:trosmart/logic/auth/auth_service.dart';
import 'package:trosmart/models/user/app_pages.dart';
import 'package:trosmart/views/auth/login_screen.dart';
import 'package:trosmart/views/user/UR_LichSuXemPhong.dart';
import '../../shared/app_colors.dart';
import '../../widgets/user/sidebar_item.dart';

class AppSidebar extends StatelessWidget {
  final String activePage;
  final Function(String) onPageSelected;
  final bool isPermanent;

  const AppSidebar({
    super.key,
    required this.activePage,
    required this.onPageSelected,
    this.isPermanent = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      children: [
        _buildHeader(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              _item(LucideIcons.home, AppPages.home),
              _item(LucideIcons.creditCard, AppPages.payment),
              _item(LucideIcons.fileText, AppPages.contract),
              _item(LucideIcons.search, AppPages.searchroom),
              SidebarItem(
                icon: LucideIcons.calendarClock,
                title: 'Lịch sử xem phòng',
                isActive: false,
                onTap: () => _openViewingHistory(context),
              ),
              _item(LucideIcons.alertTriangle, AppPages.reportIssue),
              _item(LucideIcons.messageCircle, AppPages.chat),
              _item(LucideIcons.bell, AppPages.notifications, hasDot: true),
              const Divider(height: 32),
              _item(LucideIcons.users, AppPages.accommodationShare),
              _item(LucideIcons.barChart2, AppPages.stats),
              _item(LucideIcons.user, AppPages.profileDetail),
            ],
          ),
        ),
        _buildFooterProfile(context),
      ],
    );

    if (isPermanent) {
      return Container(
        width: 280,
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            right: BorderSide(color: Color(0xFFE5E7EB), width: 1),
          ),
        ),
        child: content,
      );
    }

    return Drawer(
      width: 280,
      backgroundColor: Colors.white,
      child: content,
    );
  }

  // Hàm tạo item nhanh để code sạch hơn
  Widget _item(IconData icon, String title, {String? badge, bool hasDot = false}) {
    return SidebarItem(
      icon: icon,
      title: title,
      badge: badge,
      hasDot: hasDot,
      isActive: activePage == title,
      onTap: () => onPageSelected(title),
    );
  }

  Future<void> _openViewingHistory(BuildContext context) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!isPermanent && navigator.canPop()) {
      navigator.pop();
    }
    final maKhach = await AuthService().getMaKhach();
    if (maKhach == null) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Vui lòng đăng nhập để xem lịch sử hẹn xem phòng!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    navigator.push(
      MaterialPageRoute(
        builder: (_) => UrLichSuXemPhong(maKhach: maKhach),
      ),
    );
  }

  Widget _buildHeader() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      child: Row(
        children: [
          CircleAvatar(
            radius: 5,
            backgroundColor: AppColors.adminDarkPurple,
          ),
          SizedBox(width: 12),
          Text(
            'TroSmart',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterProfile(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.backgroundGray,
      child: Column(
        children: [
          ValueListenableBuilder<int>(
            valueListenable: AuthService.sessionVersion,
            builder: (context, _, _) {
              return FutureBuilder<Map<String, String>>(
                future: AuthService().getSessionDisplayInfo(),
                builder: (context, snapshot) {
                  final hoTen = snapshot.data?['hoTen'] ?? '';
                  final email = snapshot.data?['email'] ?? '';
                  final tenDangNhap = snapshot.data?['tenDangNhap'] ?? '';
                  final displayName =
                      hoTen.isNotEmpty ? hoTen : 'Khách thuê';
                  final subText = email.isNotEmpty
                      ? email
                      : (tenDangNhap.isNotEmpty
                          ? '@$tenDangNhap'
                          : 'Người thuê');
                  final initial = displayName.isNotEmpty
                      ? displayName[0].toUpperCase()
                      : 'K';

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFF00D1B2),
                      child: Text(
                        initial,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      displayName,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      subText,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11),
                    ),
                    contentPadding: EdgeInsets.zero,
                  );
                },
              );
            },
          ),
          SidebarItem(
            icon: LucideIcons.logOut,
            title: 'Đăng xuất',
            onTap: () async {
              await AuthService().logout();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (Route<dynamic> route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}