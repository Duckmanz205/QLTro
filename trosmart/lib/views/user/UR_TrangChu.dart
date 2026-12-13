import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../logic/auth/auth_service.dart';
import '../../logic/user/user_payment_controller.dart';
import '../../models/admin/phong_view_model.dart';
import '../../services/search_recommendation_service.dart';
import '../../shared/api_constants.dart';
import 'package:intl/intl.dart';
import 'package:trosmart/services/thong_bao_service.dart';
import 'package:trosmart/models/thong_bao.dart';
import 'UR_ChiTietPhong.dart';
import 'UR_VietQRPage.dart';

class UserHomeScreen extends StatelessWidget {
  const UserHomeScreen({super.key});

  String _formatCurrency(double amount) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Consumer<UserPaymentController>(
        builder: (context, controller, child) {
          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcomeSection(controller),
                const SizedBox(height: 24),
                if (controller.activeInvoice != null) ...[
                  _buildPaymentHeroCard(context, controller),
                  const SizedBox(height: 32),
                  _buildOverviewBento(controller),
                  const SizedBox(height: 32),
                ],
                _RecommendedRoomsSection(maKhach: controller.maKhach),
                const SizedBox(height: 32),
                _buildNotificationsSection(controller.maKhach),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }


  Widget _buildWelcomeSection(UserPaymentController controller) {
    String firstName = "Khách";
    if (controller.currentUserName.isNotEmpty) {
      final parts = controller.currentUserName.split(' ');
      firstName = parts.last;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Flexible(child: Text("Hôm nay của bạn thế nào?", style: TextStyle(fontSize: 16, color: Color(0xFF6B5E8C)))),
            const SizedBox(width: 8),
            Expanded(child: Container(height: 1, decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFD1D5DB), style: BorderStyle.solid))))),
          ],
        ),
        const SizedBox(height: 3),
        Text("Xin chào, $firstName!", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF6750A4))),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(width: 10, height: 10, color: const Color(0xFF6750A4)),
            const SizedBox(width: 8),
            const Expanded(child: Text("TỔNG QUAN TIỀN NHÀ", style: TextStyle(fontSize: 16, letterSpacing: 1.6, color: Color(0xFF49454F)))),
          ],
        )
      ],
    );
  }

  Widget _buildPaymentHeroCard(BuildContext context, UserPaymentController controller) {
    final invoice = controller.activeInvoice!;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black.withOpacity(0.08)),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 4))],
      ),
      child: Stack(
        children: [
          // Gradient nền thẻ
          Positioned.fill(
            child: Container(decoration: BoxDecoration(color: const Color(0xFFB794F4).withOpacity(0.05))),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Tổng tiền cần trả", style: TextStyle(fontSize: 16, color: Color(0xFF49454F))),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(_formatCurrency(invoice.tongTien), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1C1B1F))),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0x1A6750A4), borderRadius: BorderRadius.circular(12)),
                    child: Text("HẠN: ${invoice.hanThanhToanDisplay}", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF6750A4))),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Tiến độ thanh toán", style: TextStyle(fontSize: 11, color: Color(0xFF49454F))),
                  Text(invoice.trangThai == 'Đã thanh toán' ? "100%" : "0%", style: const TextStyle(fontSize: 11, color: Color(0xFF49454F))),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LinearProgressIndicator(
                  value: invoice.trangThai == 'Đã thanh toán' ? 1.0 : 0.0,
                  backgroundColor: const Color(0xFFE6E1E5),
                  color: const Color(0xFF6750A4),
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: invoice.trangThai == 'Đã thanh toán'
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (routeContext) => ChangeNotifierProvider.value(
                                value: controller,
                                child: UrVietQRPage(invoice: invoice),
                              ),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6750A4),
                    disabledBackgroundColor: const Color(0xFFE6E1E5),
                    disabledForegroundColor: const Color(0xFF49454F).withValues(alpha: 0.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: invoice.trangThai == 'Đã thanh toán' ? 0 : 5,
                    shadowColor: const Color(0x406750A4),
                  ),
                  icon: Icon(
                    invoice.trangThai == 'Đã thanh toán' ? Icons.check_circle : Icons.payment, 
                    color: invoice.trangThai == 'Đã thanh toán' ? const Color(0xFF49454F).withValues(alpha: 0.5) : Colors.white, 
                    size: 18
                  ),
                  label: Text(
                    invoice.trangThai == 'Đã thanh toán' ? "Đã thanh toán" : "Thanh toán", 
                    style: TextStyle(
                      fontSize: 16, 
                      fontWeight: FontWeight.bold, 
                      color: invoice.trangThai == 'Đã thanh toán' ? const Color(0xFF49454F).withValues(alpha: 0.5) : Colors.white
                    )
                  ),
                ),
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewBento(UserPaymentController controller) {
    final invoice = controller.activeInvoice!;
    return Column(
      children: [
        Row(
          children: [
            const Text("Tổng quan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1C1B1F))),
            const SizedBox(width: 12),
            Container(width: 12, height: 12, color: const Color(0xFF6750A4)),
          ],
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.15,
          children: [
            _buildBentoItem("Tiền thuê", _formatCurrency(invoice.tienPhong), Icons.home, const Color(0xFF6750A4)),
            _buildBentoItem("Điện nước", _formatCurrency(invoice.tienDien + invoice.tienNuoc), Icons.water_drop, const Color(0xFF625B71)),
            _buildBentoItem("Dịch vụ", _formatCurrency(invoice.tienDichVu), Icons.cleaning_services, const Color(0xFF616114)),
            _buildBentoItem("Tháng/Năm", "${invoice.thang}/${invoice.nam}", Icons.calendar_today, const Color(0xFF6B5E8C)),
          ],
        ),
      ],
    );
  }

  Widget _buildBentoItem(String title, String value, IconData icon, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black.withOpacity(0.08)),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: iconColor, size: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 14, color: Color(0xFF49454F))),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1C1B1F))),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildNotificationsSection(int? maKhach) {
    if (maKhach == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Thông báo mới", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1C1B1F))),
        const SizedBox(height: 16),
        FutureBuilder<List<ThongBao>>(
          future: ThongBaoService().getThongBaoForUser(maKhach),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(color: Color(0xFF6750A4)),
                ),
              );
            }
            if (snapshot.hasError) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text("Lỗi tải thông báo: ${snapshot.error}", style: const TextStyle(color: Colors.red)),
              );
            }
            final list = snapshot.data ?? [];
            if (list.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Text(
                  "Không có thông báo mới.",
                  style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                ),
              );
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: list.length > 5 ? 5 : list.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final tb = list[index];
                return _buildNotificationCard(
                  icon: Icons.notifications,
                  iconBg: const Color(0x1A6750A4),
                  iconColor: const Color(0xFF6750A4),
                  title: tb.tieuDe,
                  subtitle: tb.noiDung ?? '',
                  time: tb.ngayGui != null ? DateFormat('dd/MM/yyyy HH:mm').format(tb.ngayGui!) : 'Mới đây',
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildFilterChip(String text, {bool isActive = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF6750A4) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: isActive ? null : Border.all(color: Colors.black.withOpacity(0.08)),
        boxShadow: isActive ? const [BoxShadow(color: Color(0x336750A4), blurRadius: 6, offset: Offset(0, 2))] : null,
      ),
      child: Text(text, style: TextStyle(fontSize: 14, fontWeight: isActive ? FontWeight.bold : FontWeight.w500, color: isActive ? Colors.white : const Color(0xFF49454F))),
    );
  }

  Widget _buildNotificationCard({
    required IconData icon, required Color iconBg, required Color iconColor,
    required String title, required String subtitle, required String time,
    double opacity = 1.0,
  }) {
    return Opacity(
      opacity: opacity,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 4))],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(4)),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1C1B1F))),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF49454F))),
                  const SizedBox(height: 4),
                  Text(time, style: const TextStyle(fontSize: 10, fontStyle: FontStyle.italic, color: Color(0xFF6B5E8C))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecommendedRoomsSection extends StatefulWidget {
  final int? maKhach;

  const _RecommendedRoomsSection({required this.maKhach});

  @override
  State<_RecommendedRoomsSection> createState() =>
      _RecommendedRoomsSectionState();
}

class _RecommendedRoomsSectionState extends State<_RecommendedRoomsSection> {
  final SearchRecommendationService _service = SearchRecommendationService();

  bool _isLoading = true;
  String? _error;
  List<PhongViewModel> _rooms = [];

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
  }

  @override
  void didUpdateWidget(covariant _RecommendedRoomsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.maKhach != widget.maKhach && widget.maKhach != null) {
      _loadRecommendations();
    }
  }

  Future<void> _loadRecommendations() async {
    final maKhach = widget.maKhach ?? await AuthService().getMaKhach();
    if (maKhach == null || maKhach <= 0) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _rooms = [];
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final res = await _service.getRecommendations(maKhach);
      if (!mounted) return;
      setState(() {
        _rooms = res.items;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  const Flexible(
                    child: Text(
                      "Gợi ý cho bạn",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1C1B1F),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 12,
                    height: 12,
                    color: const Color(0xFF6750A4),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: _isLoading ? null : _loadRecommendations,
              tooltip: 'Làm mới gợi ý',
              visualDensity: VisualDensity.compact,
              icon: const Icon(
                Icons.refresh_rounded,
                size: 20,
                color: Color(0xFF6750A4),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(color: Color(0xFF6750A4)),
            ),
          )
        else if (_error != null || _rooms.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12.0),
            child: Text(
              "Chưa có phòng gợi ý phù hợp.",
              style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
            ),
          )
        else
          SizedBox(
            height: 226,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(vertical: 4),
              itemCount: _rooms.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) => _buildRoomCard(_rooms[index]),
            ),
          ),
      ],
    );
  }

  Widget _buildRoomCard(PhongViewModel room) {
    final rawUrl = (room.hinhAnhPhong?.trim().isNotEmpty == true)
        ? room.hinhAnhPhong?.trim()
        : room.hinhAnhCoSo?.trim();
    final imageUrl = ApiConstants.formatImageUrl(rawUrl);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RoomDetailView(room: room),
          ),
        ).then((_) => _loadRecommendations());
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 185,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
              child: SizedBox(
                height: 96,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (imageUrl != null && imageUrl.isNotEmpty)
                      Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => _buildImageFallback(),
                      )
                    else
                      _buildImageFallback(),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          room.displayStatus,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF6750A4),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Phòng ${room.soPhong}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1C1B1F),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          room.tenCoSo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF49454F),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "${room.giaThueText}/tháng",
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF6750A4),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          room.dienTichText,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF6B5E8C),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageFallback() {
    return Container(
      color: const Color(0x1A6750A4),
      child: const Center(
        child: Icon(
          Icons.home_work_outlined,
          color: Color(0xFF6750A4),
          size: 32,
        ),
      ),
    );
  }
}