import 'package:flutter/material.dart';
import '../../core/theme/reelplay_theme.dart';
import 'home_screen.dart';
import 'search_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(onSearchTap: () => setState(() => _currentIndex = 1)),
          const SearchScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: ReelPlayTheme.surface,
        indicatorColor: ReelPlayTheme.primaryRed.withValues(alpha: 0.2),
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(
              Icons.home_rounded,
              color: ReelPlayTheme.primaryRed,
            ),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_rounded),
            selectedIcon: Icon(
              Icons.search_rounded,
              color: ReelPlayTheme.primaryRed,
            ),
            label: 'Search',
          ),
        ],
      ),
    );
  }
}
