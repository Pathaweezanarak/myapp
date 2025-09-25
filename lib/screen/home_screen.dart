import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class AppColors {
  static const background = Color(0xFF0E0F13);
  static const surface    = Color(0xFF151821);
  static const primary    = Color(0xFF8B5CF6);
  static const secondary  = Color(0xFF22D3EE);
  static const text       = Colors.white;
  static const subtext    = Colors.white70;
  static const navBg      = Color(0xFF0F1116);
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static const double _outerNavHeight = 65;
  static const double _innerNavHeight = 60;

  final List<Widget> screens = const [
    Center(child: Text('Home Page')),
    Center(child: Text('Favorite Page')),
    Center(child: Text('Settings Page')),
    Center(child: Text('Profile Page')),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final innerBarBottom = _outerNavHeight + bottomInset + 12;
    final bodyBottomPadding = innerBarBottom + _innerNavHeight + 12;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          color: AppColors.text,
          onPressed: () {},
        ),
        title: const Text(
          'My App',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
            letterSpacing: 0.2,
          ),
        ),
        actions: const [
          // ปุ่มค้นหา (ถ้ายังอยากให้มี)
          Padding(
            padding: EdgeInsets.only(right: 4),
            child: Icon(Icons.search, color: AppColors.text),
          ),
          // ✅ ปุ่มออกจากระบบ (ใช้ FirebaseAuth.signOut() ภายใน LogoutButton)
          
        ],
      ),
      body: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: bodyBottomPadding),
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: AppColors.text),
              child: screens[_selectedIndex],
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: innerBarBottom,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.navBg,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 18,
                    spreadRadius: 0,
                    offset: Offset(0, 6),
                    color: Colors.black26,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: SizedBox(
                  height: _innerNavHeight,
                  child: BottomNavigationBar(
                    backgroundColor: Colors.transparent,
                    currentIndex: _selectedIndex,
                    selectedItemColor: AppColors.primary,
                    unselectedItemColor: AppColors.subtext,
                    selectedIconTheme: const IconThemeData(size: 28),
                    unselectedIconTheme: const IconThemeData(size: 24),
                    selectedFontSize: 13,
                    unselectedFontSize: 12,
                    type: BottomNavigationBarType.fixed,
                    showUnselectedLabels: true,
                    onTap: (index) => setState(() => _selectedIndex = index),
                    items: const [
                      BottomNavigationBarItem(icon: Icon(Icons.home),     label: 'Home'),
                      BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favorite'),
                      BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
                      BottomNavigationBarItem(icon: Icon(Icons.person),   label: 'Profile'),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 24,
            bottom: innerBarBottom + _innerNavHeight + 16,
            child: FloatingActionButton(
              onPressed: () {},
              backgroundColor: AppColors.secondary,
              foregroundColor: AppColors.background,
              child: const Icon(Icons.add),
            ),
          ),
        ],
      ),
    );
  }
}
