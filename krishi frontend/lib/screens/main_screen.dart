import 'package:flutter/material.dart';

import 'dashboard/dashboard_screen.dart';
import 'crops/select_crops_screen.dart';
import 'tools/tools_screen.dart';
import 'menu/menu_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    SelectCropsScreen(),
    ToolsScreen(),
    MenuScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],

      // ❌ No FloatingActionButton (camera removed from center)
      // floatingActionButton: null,

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF22C55E),
        unselectedItemColor: Colors.grey,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        showUnselectedLabels: true,
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_rounded),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_florist_outlined),
            label: "My Crops",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.build_outlined),
            label: "Tools",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_rounded),
            label: "Menu",
          ),
        ],
      ),
    );
  }
}
