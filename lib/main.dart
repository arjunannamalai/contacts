import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/group_provider.dart';
import 'screens/login_signup_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/user_home_screen.dart';
import 'screens/group_detail_screen.dart';
import 'screens/messages_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => GroupProvider()),
      ],
      child: MaterialApp(
        title: 'Group Messaging App',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            if (authProvider.isLoggedIn) {
              if (authProvider.isAdmin) {
                return const AdminDashboardScreen();
              } else {
                return const UserHomeScreen();
              }
            } else {
              return const LoginSignupScreen();
            }
          },
        ),
        routes: {
          '/login': (context) => const LoginSignupScreen(),
          '/home': (context) => Consumer<AuthProvider>(
            builder: (context, authProvider, _) {
              if (authProvider.isAdmin) {
                return const AdminDashboardScreen();
              } else {
                return const UserHomeScreen();
              }
            },
          ),
          '/group-detail': (context) {
            final groupId = ModalRoute.of(context)!.settings.arguments as int;
            return GroupDetailScreen(groupId: groupId);
          },
          '/messages': (context) {
            final groupId = ModalRoute.of(context)!.settings.arguments as int;
            return MessagesScreen(groupId: groupId);
          },
        },
      ),
    );
  }
}
