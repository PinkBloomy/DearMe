import 'package:flutter/material.dart';
import 'package:dear_me/services/auth_service.dart';
import 'package:dear_me/services/notification_service.dart';
import 'package:dear_me/screens/login_screen.dart';
import 'package:dear_me/screens/home_screen.dart';

/// AuthWrapper automatically handles navigation based on user authentication state
/// - If user is logged in → HomeScreen
/// - If user is NOT logged in → LoginScreen
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return StreamBuilder(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        // While checking auth state, show loading screen
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: const Color(0xFFFDE8ED),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Color(0xFFC0445A)),
                  const SizedBox(height: 20),
                  Text(
                    'Loading DearMe...',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          );
        }

        // If user is logged in
        if (snapshot.hasData && snapshot.data != null) {
          // Request notification permission when user logs in
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            final notificationService = NotificationService();
            await notificationService.requestNotificationPermission();
          });
          return const HomeScreen();
        }

        // If user is NOT logged in
        return const LoginScreen();
      },
    );
  }
}
