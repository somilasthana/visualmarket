import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';
import 'home_feed.dart';
import 'placeholder_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.userEmail,
    required this.onLogout,
  });

  final String userEmail;
  final Future<void> Function() onLogout;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomeFeed(),
      const PlaceholderScreen(title: 'Explore'),
      const PlaceholderScreen(title: 'Library'),
      const PlaceholderScreen(title: 'Notifications'),
      PlaceholderScreen(
        title: 'Profile',
        actionLabel: 'Log out',
        onAction: widget.onLogout,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        backgroundColor: Colors.white,
        indicatorColor: AppColors.gold.withValues(alpha: 0.22),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? AppColors.navy : AppColors.muted,
          );
        }),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: AppColors.navy),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore, color: AppColors.navy),
            label: 'Explore',
          ),
          const NavigationDestination(
            icon: Icon(Icons.local_library_outlined),
            selectedIcon: Icon(Icons.local_library, color: AppColors.navy),
            label: 'Library',
          ),
          const NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            selectedIcon: Icon(Icons.notifications, color: AppColors.navy),
            label: 'Notifications',
          ),
          NavigationDestination(
            icon: _ProfileGlyph(email: widget.userEmail, selected: false),
            selectedIcon: _ProfileGlyph(email: widget.userEmail, selected: true),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _ProfileGlyph extends StatelessWidget {
  const _ProfileGlyph({required this.email, required this.selected});

  final String email;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final initial = email.trim().isEmpty ? 'U' : email.trim()[0].toUpperCase();
    return CircleAvatar(
      radius: 12,
      backgroundColor: selected ? AppColors.navy : AppColors.navySoft,
      child: Text(
        initial,
        style: GoogleFonts.manrope(
          color: AppColors.goldSoft,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
