import 'package:flutter/material.dart';

/// Shared Bottom Navigation Bar Widget
/// Dùng cho tất cả screens (old & new)
class CommonBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isDark;
  final bool isVietnamese;

  const CommonBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.isDark,
    this.isVietnamese = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: const Color(0xFF6366F1),
        unselectedItemColor: isDark ? Colors.grey[500] : Colors.grey[600],
        selectedFontSize: 12,
        unselectedFontSize: 11,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined, size: 24),
            activeIcon: const Icon(Icons.home, size: 24),
            label: isVietnamese ? 'Trang chủ' : 'Home',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.explore_outlined, size: 24),
            activeIcon: const Icon(Icons.explore, size: 24),
            label: isVietnamese ? 'Khám phá' : 'Explore',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.bookmark_outline, size: 24),
            activeIcon: const Icon(Icons.bookmark, size: 24),
            label: isVietnamese ? 'Thư viện' : 'Library',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline, size: 24),
            activeIcon: const Icon(Icons.person, size: 24),
            label: isVietnamese ? 'Cá nhân' : 'Profile',
          ),
        ],
      ),
    );
  }
}

