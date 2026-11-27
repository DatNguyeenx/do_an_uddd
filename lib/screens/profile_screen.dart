import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../provider/checkin_provider.dart';
import '../provider/place_provider.dart';
import '../provider/post_provider.dart';
import '../provider/profile_provider.dart';
import '../services/session_service.dart';
import 'edit_profile_page.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    if (profile.isGuest) return const _GuestProfile();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Cá nhân',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.settings_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 34),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const EditProfilePage(pickAvatar: true),
                  ),
                ),
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 54,
                      foregroundImage: profile.avatarUrl == null
                          ? null
                          : NetworkImage(profile.avatarUrl!),
                      onForegroundImageError:
                          profile.avatarUrl == null ? null : (_, _) {},
                      backgroundColor: AppColors.accent,
                      child: const Icon(
                        Icons.person,
                        size: 58,
                        color: AppColors.primary,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.surface,
                            width: 3,
                          ),
                        ),
                        child: const Icon(
                          Icons.camera_alt_outlined,
                          color: Colors.white,
                          size: 17,
                          semanticLabel: 'Đổi ảnh đại diện',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                profile.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                profile.email,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              const _ActivityStats(),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.border,
                  ),
                ),
                child: Column(
                  children: [
                    profileItem(
                      icon: Icons.person_outline,
                      title: 'Họ và tên',
                      value: profile.name,
                    ),
                    const Divider(height: 28),
                    profileItem(
                      icon: Icons.email_outlined,
                      title: 'Email',
                      value: profile.email,
                    ),
                    const Divider(height: 28),
                    profileItem(
                      icon: Icons.phone_outlined,
                      title: 'Số điện thoại',
                      value: profile.phone,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                          builder: (_) => const EditProfilePage())),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text(
                    'Chỉnh sửa thông tin',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(
                      color: AppColors.dangerContainer,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => SessionService.signOut(context),
                  icon: const Icon(Icons.logout),
                  label: const Text(
                    'Đăng xuất',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

Widget profileItem({
  required IconData icon,
  required String title,
  required String value,
}) {
  return Row(
    children: [
      Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(
          icon,
          color: AppColors.primary,
        ),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Số liệu hoạt động của người dùng: địa danh yêu thích, check-in, đánh giá,
/// bài viết đã thích và đã lưu.
class _ActivityStats extends StatelessWidget {
  const _ActivityStats();

  @override
  Widget build(BuildContext context) {
    final places = context.watch<PlaceProvider>();
    final posts = context.watch<PostProvider>();
    final userId = context.watch<ProfileProvider>().userId;
    final checkIns = context.watch<CheckInProvider>().entries.length;
    final reviews = places.reviews.where((r) => r.authorId == userId).length;
    final stats = [
      (Icons.place_outlined, places.favoritePlaces.length, 'Địa danh yêu thích'),
      (Icons.add_location_alt_outlined, checkIns, 'Check-in'),
      (Icons.rate_review_outlined, reviews, 'Đánh giá'),
      (Icons.favorite_border, posts.likedCount, 'Bài đã thích'),
      (Icons.bookmark_border, posts.bookmarkedCount, 'Bài đã lưu'),
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth / 3;
          return Wrap(
            alignment: WrapAlignment.center,
            runSpacing: 16,
            children: [
              for (final (icon, value, label) in stats)
                SizedBox(
                  width: width,
                  child: Column(
                    children: [
                      Icon(icon, color: AppColors.primary, size: 22),
                      const SizedBox(height: 6),
                      Text(
                        '$value',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Tab Cá nhân khi chưa đăng nhập.
class _GuestProfile extends StatelessWidget {
  const _GuestProfile();

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 48,
                    backgroundColor: AppColors.accent,
                    child: Icon(Icons.person_outline, size: 52, color: AppColors.primary),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Bạn đang xem với tư cách khách',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Đăng nhập để lưu địa danh yêu thích, đánh giá, check-in và tham gia cộng đồng.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary, height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.of(context)
                          .pushNamedAndRemoveUntil('/login', (_) => false),
                      child: const Text('Đăng nhập / Đăng ký'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
