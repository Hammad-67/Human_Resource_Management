import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/attendance_screen.dart';
import 'screens/home_screen.dart';
import 'screens/leave_screen.dart';
import 'screens/login_screen.dart';
import 'screens/more_screen.dart';
import 'screens/salary_screen.dart';
import 'services/supabase_service.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initialize();

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const WorkNestApp(),
    ),
  );
}

class WorkNestApp extends StatelessWidget {
  const WorkNestApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return MaterialApp(
      title: 'WorkNest — Employee Hub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: appState.isAuthenticated
          ? const RootNavigationScreen()
          : const LoginScreen(),
    );
  }
}

class RootNavigationScreen extends StatelessWidget {
  const RootNavigationScreen({super.key});

  static const List<Widget> _screens = [
    HomeScreen(),
    SalaryScreen(),
    LeaveScreen(),
    AttendanceScreen(),
    MoreScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final currentIndex = appState.currentTabIndex;

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppTheme.cardBackground,
          border: Border(
            top: BorderSide(
              color: AppTheme.cardBorder,
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (index) => appState.setTabIndex(index),
          backgroundColor: AppTheme.cardBackground,
          selectedItemColor: AppTheme.navy,
          unselectedItemColor: AppTheme.mutedText,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet),
              label: 'Salary',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month),
              label: 'Leave',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.access_time),
              label: 'Attend.',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.more_horiz),
              label: 'More',
            ),
          ],
        ),
      ),
    );
  }
}
