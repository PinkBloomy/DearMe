import 'package:flutter/material.dart';
import 'package:dear_me/screens/diary_screen.dart';
import 'package:dear_me/screens/analytics_screen.dart';
import 'package:dear_me/screens/quote_screen.dart';
import 'package:dear_me/screens/profile_screen.dart';
import 'package:dear_me/screens/settings_screen.dart';
import 'package:dear_me/services/auth_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  static const pink = Color(0xFFC0445A);

  // All 4 main screens
  final List<Widget> _screens = const [
    _DashboardTab(),
    DiaryScreen(),
    AnalyticsScreen(),
    QuoteScreen(),
  ];
  void _goToTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDE8ED),
      body: Center(
        child: SizedBox(
          width: 400,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: _screens[_currentIndex],
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
              selectedItemColor: pink,
              unselectedItemColor: Colors.grey,
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.white,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.book_outlined),
                  activeIcon: Icon(Icons.book),
                  label: 'Journal',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.bar_chart_outlined),
                  activeIcon: Icon(Icons.bar_chart),
                  label: 'Analytics',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.format_quote_outlined),
                  activeIcon: Icon(Icons.format_quote),
                  label: 'Quotes',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// The actual dashboard tab content
class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  static const pink = Color(0xFFC0445A);

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final userEmail = authService.currentUser?.email ?? 'My';
    // Show just the name part before the @ symbol
    final displayName = userEmail.split('@')[0];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.person_outline, color: pink),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProfileScreen()),
          ),
        ),
        title: Text(
          '$displayName\'s Journal',
          style: const TextStyle(
            color: pink,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: pink),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFCCE4F5), Color(0xFFF5DDE5)],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Welcome card
              Container(
                margin: const EdgeInsets.all(24),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    const Text('📝', style: TextStyle(fontSize: 48)),
                    const SizedBox(height: 12),
                    const Text(
                      'A place to store your dreams',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: pink,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Capture your first thought',
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),

              // New Entry button
              ElevatedButton.icon(
                onPressed: () {
                  // Switch to Journal tab
                  final homeState = context
                      .findAncestorStateOfType<_HomeScreenState>();
                  homeState?._goToTab(1);
                },
                icon: const Icon(Icons.add),
                label: const Text('New Entry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: pink,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
