import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../provider/checkin_provider.dart';
import '../../provider/place_provider.dart';
import '../../provider/post_provider.dart';
import '../../provider/profile_provider.dart';
import '../../services/session_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/menu_tile.dart';
import '../../widgets/notification_bell.dart';
import '../checkin_page.dart';
import 'edit_profile_page.dart';
import 'profile_card.dart';
import 'profile_stats.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  void _openEdit(BuildContext context, {bool pickAvatar = false}) =>
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => EditProfilePage(pickAvatar: pickAvatar),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    if (profile.isGuest) return const _GuestProfile();
    final places = context.watch<PlaceProvider>();
    final posts = context.watch<PostProvider>();
    final checkIns = context.watch<CheckInProvider>().entries.length;
    final reviews = places.reviews
        .where((r) => r.authorId == profile.userId)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cá nhân'),
        actions: const [NotificationBell(), Gap(AppSpace.xs)],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.sm,
          AppSpace.lg,
          AppSpace.xl,
        ),
        children: [
          ProfileCard(
            name: profile.name,
            email: profile.email,
            avatarUrl: profile.avatarUrl,
            onEdit: () => _openEdit(context),
            onChangeAvatar: () => _openEdit(context, pickAvatar: true),
          ),
          const Gap(AppSpace.md),
          ProfileStats(
            items: [
              (places.favoritePlaces.length, 'Yêu thích'),
              (checkIns, 'Check-in'),
              (reviews, 'Đánh giá'),
            ],
          ),
          const Gap(AppSpace.xl),
          MenuGroup(
            title: 'Hoạt động của tôi',
            children: [
              MenuTile(
                icon: Icons.thumb_up_outlined,
                title: 'Bài đã thích',
                count: posts.likedCount,
              ),
              MenuTile(
                icon: Icons.bookmark_border_rounded,
                title: 'Bài đã lưu',
                count: posts.bookmarkedCount,
              ),
              MenuTile(
                icon: Icons.history_rounded,
                title: 'Lịch sử check-in',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const CheckInPage(showHistory: true),
                  ),
                ),
              ),
            ],
          ),
          const Gap(AppSpace.xl),
          OutlinedButton.icon(
            onPressed: () => SessionService.signOut(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: context.palette.danger,
              minimumSize: const Size.fromHeight(AppSize.button),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }
}

class _GuestProfile extends StatelessWidget {
  const _GuestProfile();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cá nhân')),
    body: ListView(
      padding: const EdgeInsets.all(AppSpace.lg),
      children: [
        EmptyState(
          icon: Icons.person_outline_rounded,
          title: 'Bạn đang xem với tư cách khách',
          message: 'Đăng nhập để lưu địa danh yêu thích, đánh giá, check-in và tham gia cộng đồng.',
          actionLabel: 'Đăng nhập / Đăng ký',
          onAction: () =>
              Navigator.of(context)
                  .pushNamedAndRemoveUntil('/login', (_) => false),
        ),
      ],
    ),
  );
}
