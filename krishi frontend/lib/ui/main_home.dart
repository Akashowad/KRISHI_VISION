import 'package:flutter/material.dart';

import 'package:krishi_vision/screens/dashboard/dashboard_screen.dart';
import 'package:krishi_vision/screens/crops/select_crops_screen.dart';
import 'package:krishi_vision/screens/tools/tools_screen.dart';
import 'package:krishi_vision/screens/menu/menu_screen.dart';

class MainHome extends StatefulWidget {
  const MainHome({super.key});

  @override
  State<MainHome> createState() => _MainHomeState();
}

class _MainHomeState extends State<MainHome> {
  int _currentIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = const [
      DashboardScreen(), // 0
      SelectCropsScreen(), // 1 → My Crops
      ToolsScreen(), // 2 → Tools
      MenuScreen(), // 3 → Menu
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF1F8F5F),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_florist),
            label: "My Crops",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.handyman),
            label: "Tools",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu),
            label: "Menu",
          ),
        ],
      ),
    );
  }
}
