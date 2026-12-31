import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:queue_less/screens/home_screen.dart';
import 'package:queue_less/screens/menu_screen.dart';
import 'package:queue_less/screens/orders_screen.dart';
import 'package:queue_less/screens/profile_screen.dart';
import 'package:queue_less/theme/app_colors.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';

class BottonNavigationBar extends StatefulWidget {
  const BottonNavigationBar({super.key});

  @override
  State<BottonNavigationBar> createState() => _BottonNavigationBarState();
}

class _BottonNavigationBarState extends State<BottonNavigationBar> {
  int _currentIndex = 0;

  void _setCurrentIndex(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  late final List<Widget> _pages = [
    HomeScreen(navigate: _setCurrentIndex),
    MenuScreen(navigate: _setCurrentIndex),
    OrdersScreen(navigate: _setCurrentIndex),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: const Border(
            top: BorderSide(color: AppColors.border, width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: SalomonBottomBar(
            currentIndex: _currentIndex,
            onTap: (i) => setState(() => _currentIndex = i),
            selectedItemColor: AppColors.deepGreen,
            unselectedItemColor: AppColors.textSecondary,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            items: [
              SalomonBottomBarItem(
                icon: const Icon(Icons.home_outlined),
                activeIcon: const Icon(Icons.home_rounded),
                title: Text(
                  "Home",
                  style: GoogleFonts.outfit(fontWeight: FontWeight.w700),
                ),
                selectedColor: AppColors.deepGreen,
              ),
              SalomonBottomBarItem(
                icon: const Icon(Icons.restaurant_menu_outlined),
                activeIcon: const Icon(Icons.restaurant_menu_rounded),
                title: Text(
                  "Menu",
                  style: GoogleFonts.outfit(fontWeight: FontWeight.w700),
                ),
                selectedColor: AppColors.deepGreen,
              ),
              SalomonBottomBarItem(
                icon: const Icon(Icons.receipt_long_outlined),
                activeIcon: const Icon(Icons.receipt_long_rounded),
                title: Text(
                  "Orders",
                  style: GoogleFonts.outfit(fontWeight: FontWeight.w700),
                ),
                selectedColor: AppColors.orange,
              ),
              SalomonBottomBarItem(
                icon: const Icon(Icons.person_outline_rounded),
                activeIcon: const Icon(Icons.person_rounded),
                title: Text(
                  "Profile",
                  style: GoogleFonts.outfit(fontWeight: FontWeight.w700),
                ),
                selectedColor: AppColors.deepGreen,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
