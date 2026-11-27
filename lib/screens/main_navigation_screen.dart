import 'package:flutter/material.dart';

import 'checkin_page.dart';
import 'places_pages.dart';
import 'posts/posts_hub_page.dart';
import 'profile/profile_page.dart';

/// Tab chỉ đổi nội dung; trang chi tiết dùng Navigator.push ở màn hình tương ứng.
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    // Chữ phóng to quá 1.3 lần thì 4 nhãn không đủ chỗ trên một dòng.
    final largeText = MediaQuery.textScalerOf(context).scale(14) / 14 > 1.3;
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _index,
          children: [
            ExplorePage(
              onOpenCheckIn: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CheckInPage()),
              ),
            ),
            const PostsHubPage(),
            const FavoritesPage(),
            const ProfilePage(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        labelBehavior: largeText
            ? NavigationDestinationLabelBehavior.onlyShowSelected
            : NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Khám phá',
          ),
          NavigationDestination(
            icon: Icon(Icons.article_outlined),
            selectedIcon: Icon(Icons.article_rounded),
            label: 'Bài viết',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Đã lưu',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Cá nhân',
          ),
        ],
      ),
    );
  }
}
