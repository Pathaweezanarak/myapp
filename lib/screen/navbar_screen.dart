import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';

import 'package:my_app/screen/welcome_screen.dart'; 
import 'package:my_app/screen/home_screen.dart';     
import 'package:my_app/screen/search_screen.dart';  
import 'package:my_app/screen/profile_screen.dart';

class NavbarScreen extends StatefulWidget {
  const NavbarScreen({super.key});

  @override
  State<NavbarScreen> createState() => _NavbarScreenState();
}

class _NavbarScreenState extends State<NavbarScreen> {
  int _selectedIndex = 0;

 
  final _pages = const <Widget>[
    WelcomeScreen(), 
    HomeScreen(),    
    SearchScreen(),  
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: CurvedNavigationBar(
        index: _selectedIndex,
        backgroundColor: Colors.transparent,
        color: const Color(0xFF1A1C23),
        buttonBackgroundColor: const Color(0xFF8B5CF6),
        animationDuration: const Duration(milliseconds: 500),
        animationCurve: Curves.easeInOut,
        height: 65,
        items: const [
          Icon(Icons.home_outlined,   size: 30, color: Colors.white), // Welcome
          Icon(Icons.search_outlined, size: 30, color: Colors.white), // Home
          Icon(Icons.play_circle_fill,size: 30, color: Colors.white), // Video (SearchScreen)
          Icon(Icons.person_outline,  size: 30, color: Colors.white), // Profile
        ],
        onTap: (i) => setState(() => _selectedIndex = i),
      ),
    );
  }
}
