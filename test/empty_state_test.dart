import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:worknest/models/models.dart';
import 'package:worknest/screens/outdoor_screen.dart';
import 'package:worknest/screens/polls_screen.dart';
import 'package:worknest/screens/salary_screen.dart';
import 'package:worknest/state/app_state.dart';

void main() {
  test('fresh AppState has no sample data masquerading as real data', () {
    final state = AppState();
    expect(state.isDemoMode, isFalse);
    expect(state.salaryMonths, isEmpty);
    expect(state.currentSalary, isNull);
    expect(state.leaveBalances, isEmpty);
    expect(state.leaveApplications, isEmpty);
    expect(state.recentAttendance, isEmpty);
    expect(state.polls, isEmpty);
    expect(state.announcements, isEmpty);
    expect(state.cases, isEmpty);
    expect(state.presentCount, 0);
    expect(state.absentCount, 0);
    expect(state.isCheckedIn, isFalse);
  });

  test('demo mode seeds sample data explicitly', () {
    final state = AppState();
    state.loginAsDemoUser();
    expect(state.isDemoMode, isTrue);
    expect(state.salaryMonths, isNotEmpty);
    expect(state.employee.name, 'Ahmed Raza');
  });

  test('leave balance guard rejects requests beyond balance', () async {
    final state = AppState();
    state.loginAsDemoUser();
    await expectLater(
      state.applyLeave(
          type: 'Annual', dates: '1-30 Dec', reason: 'Trip', days: 30),
      throwsException,
    );
  });

  test('model parsing does not invent salary or documents', () {
    final salary = SalaryMonth.fromMap(const {});
    expect(salary.netPay, 0);
    final employee = Employee.fromMap(const {'name': 'Test User'});
    expect(employee.documents, isEmpty);
    expect(employee.firstName, 'Test');
    expect(
        const Employee(
          id: '',
          name: '',
          role: 'employee',
          department: '',
          joinedDate: '',
          manager: '',
          location: '',
          shift: '',
          email: '',
          phone: '',
          emergencyContact: '',
          documents: [],
        ).firstName,
        'there');
  });

  testWidgets('empty salary/polls/outdoor screens render without crashing',
      (tester) async {
    final state = AppState();
    // Authenticated but with no data: use testing hook then clear via logout
    // path is not applicable, so render screens directly with empty state.
    for (final screen in const [
      SalaryScreen(),
      PollsScreen(),
      OutdoorScreen()
    ]) {
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: state,
          child: MaterialApp(home: screen),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    expect(find.text('No field visit scheduled'), findsOneWidget);
  });
}
