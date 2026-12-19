import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/localization/app_localizations.dart';
import '../features/disease_detection/image_capture_screen.dart';
import '../features/disease_library/disease_library_screen.dart';
import '../features/farm_notes/farm_notes_screen.dart';
import '../features/home/home_screen.dart';
import '../features/profile/profile_screen.dart';

class MainBottomNavigation extends StatefulWidget {
  const MainBottomNavigation({super.key});

  @override
  State<MainBottomNavigation> createState() => _MainBottomNavigationState();
}

class _MainBottomNavigationState extends State<MainBottomNavigation> {
  int _currentIndex = 0;

  void _switchTab(int index) {
    if (index >= 0 && index < 4) {
      setState(() => _currentIndex = index);
    }
  }

  late final List<Widget> _screens = [
    HomeScreen(onSwitchTab: _switchTab),
    const DiseaseLibraryScreen(),
    const FarmNotesScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: _screens[_currentIndex],
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ImageCaptureScreen()),
          );
        },
        backgroundColor: AppColors.primaryOlive,
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.camera_alt, color: Colors.white, size: 28),
      ),
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 62),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                child: _buildNavItem(
                  Icons.home_outlined,
                  Icons.home,
                  l10n.navHome,
                  0,
                ),
              ),
              Expanded(
                child: _buildNavItem(
                  Icons.menu_book_outlined,
                  Icons.menu_book,
                  l10n.navLibrary,
                  1,
                ),
              ),
              const SizedBox(width: 48), // Gap for Floating Scan Button
              Expanded(
                child: _buildNavItem(
                  Icons.note_alt_outlined,
                  Icons.note_alt,
                  l10n.navNotes,
                  2,
                ),
              ),
              Expanded(
                child: _buildNavItem(
                  Icons.person_outline,
                  Icons.person,
                  l10n.navProfile,
                  3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    IconData outline,
    IconData filled,
    String label,
    int index,
  ) {
    final bool isSelected = _currentIndex == index;
    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSelected ? filled : outline,
            color: isSelected ? AppColors.primaryOlive : AppColors.textMuted,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              height: 1.5,
              leadingDistribution: TextLeadingDistribution.even,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? AppColors.primaryOlive : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
