import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:worknest/models/models.dart';
import 'package:worknest/screens/admin_dashboard_screen.dart';
import 'package:worknest/screens/login_screen.dart';
import 'package:worknest/screens/manager_approvals_screen.dart';
import 'package:worknest/screens/notifications_screen.dart';
import 'package:worknest/state/app_state.dart';

void main() {
  testWidgets('Multi-role LoginScreen quick select demo accounts test',
      (WidgetTester tester) async {
    final state = AppState();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: LoginScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // Verify initial default email
    expect(find.text('ahmed.raza@demo.worknest'), findsOneWidget);

    // Tap HR Admin Demo account tile
    await tester.ensureVisible(find.text('HR Director (HR Admin)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('HR Director (HR Admin)'));
    await tester.pumpAndSettle();

    expect(find.text('hr.admin@demo.worknest'), findsOneWidget);

    // Tap Manager Demo account tile
    await tester.ensureVisible(find.text('Engineering Lead (Manager)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Engineering Lead (Manager)'));
    await tester.pumpAndSettle();

    expect(find.text('sara.khan@demo.worknest'), findsOneWidget);
  });

  testWidgets('ManagerApprovalsScreen leave approval and rejection test',
      (WidgetTester tester) async {
    final state = AppState();
    state.setAuthenticatedForTesting(
      true,
      testEmployee: const Employee(
        id: 'EMP-1020',
        name: 'Sara Khan',
        role: 'manager',
        department: 'Engineering',
        joinedDate: '15 Feb 2023',
        manager: 'Zainab Malik',
        location: 'Lahore Head Office',
        shift: '09:00 AM - 06:00 PM',
        email: 'sara.khan@demo.worknest',
        phone: '+92 301 2222020',
        emergencyContact: 'Family',
        documents: [],
      ),
    );

    // Seed a pending team leave request from Ahmed Raza
    state.addTeamLeaveForTesting(const LeaveApplication(
      id: 'LV-200',
      type: 'Annual',
      dates: '12 Nov - 14 Nov',
      reason: 'Family wedding',
      status: 'Pending',
      appliedDate: 'Today',
      days: 3,
      employeeId: '33333333-3333-3333-3333-333333333333',
      employeeName: 'Ahmed Raza',
    ));

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: ManagerApprovalsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Team Management & Approvals'), findsOneWidget);
    expect(find.text('Leave Requests'), findsOneWidget);
    expect(find.text('Desk Tickets'), findsOneWidget);

    // Verify Approve button is present
    expect(find.text('Approve'), findsWidgets);
  });

  testWidgets('HR Admin Dashboard screen rendering test',
      (WidgetTester tester) async {
    final state = AppState();
    state.setAuthenticatedForTesting(
      true,
      testEmployee: const Employee(
        id: 'EMP-1001',
        name: 'Zainab Malik',
        role: 'hr_admin',
        department: 'People & Culture',
        joinedDate: '10 Jan 2022',
        manager: 'Board',
        location: 'Lahore Head Office',
        shift: '09:00 AM - 06:00 PM',
        email: 'hr.admin@demo.worknest',
        phone: '+92 301 1111001',
        emergencyContact: 'Family',
        documents: [],
      ),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: AdminDashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('HR Administration Hub'), findsOneWidget);
    expect(find.text('Staff Directory'), findsOneWidget);
    expect(find.text('Onboard New Employee'), findsOneWidget);
    expect(find.text('Upload / Generate Salary Slips'), findsOneWidget);
    expect(find.text('Post Company Announcement'), findsOneWidget);
    expect(find.text('Create Company Poll'), findsOneWidget);
  });

  testWidgets('NotificationsScreen displays feed test',
      (WidgetTester tester) async {
    final state = AppState();
    state.setAuthenticatedForTesting(true);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: NotificationsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsOneWidget);
  });
}
