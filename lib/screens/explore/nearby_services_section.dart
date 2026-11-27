import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/place.dart';
import '../../services/link_launcher.dart';
import '../../theme/app_theme.dart';
import '../../utils/external_links.dart';
import '../../widgets/section_header.dart';

/// "Lưu trú & ăn uống": danh sách dọc mở Google Maps hoặc Booking.com.
/// Danh sách dọc không tràn ngang khi chữ to như hàng nút cũ.
class NearbyServicesSection extends StatelessWidget {
  const NearbyServicesSection({super.key, required this.place});

  final Place place;

  Future<void> _open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    final opened = await context.read<LinkLauncher>().open(uri);
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Không mở được liên kết. Vui lòng thử lại.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final divider = Divider(height: 1, color: context.palette.border);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          title: 'Lưu trú & ăn uống',
          padding: EdgeInsets.zero,
        ),
        const Gap(AppSpace.sm),
        Card(
          child: Column(
            children: [
              _ServiceTile(
                icon: Icons.hotel_outlined,
                title: 'Khách sạn gần đây',
                subtitle: 'Mở Google Maps',
                onTap: () => _open(context, ExternalLinks.hotelsNear(place)),
              ),
              divider,
              _ServiceTile(
                icon: Icons.restaurant_outlined,
                title: 'Quán ăn gần đây',
                subtitle: 'Mở Google Maps',
                onTap: () =>
                    _open(context, ExternalLinks.restaurantsNear(place)),
              ),
              divider,
              _ServiceTile(
                icon: Icons.bed_outlined,
                title: 'Đặt phòng',
                subtitle: 'Booking.com',
                onTap: () => _open(context, ExternalLinks.bookingSearch(place)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: palette.surfaceMuted,
          borderRadius: AppRadius.mdAll,
        ),
        child: Icon(icon, size: 20, color: palette.primary),
      ),
      title: Text(title),
      subtitle: Text(
        subtitle,
        style: context.text.bodySmall!.copyWith(color: palette.textSecondary),
      ),
      trailing: Icon(
        Icons.open_in_new_rounded,
        size: 20,
        color: palette.textMuted,
      ),
    );
  }
}
