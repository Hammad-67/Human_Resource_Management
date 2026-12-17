import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:worknest/main.dart';
import 'package:worknest/state/app_state.dart';

void main() {
  testWidgets('Full WorkNest comprehensive flow and interaction test',
      (WidgetTester tester) async {
    // Set 360 x 800 phone resolution to verify 360px layout safety
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final appState = AppState();
    appState.setAuthenticatedForTesting(true);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: appState,
        child: const WorkNestApp(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. HOME SCREEN VERIFICATION
    expect(find.textContaining(', Ahmed'), findsOneWidget);
    expect(find.text('Checked in 9:02 AM'), findsOneWidget);
    expect(find.text('PKR 121,000'), findsWidgets);

    // 2. SALARY TAB NAVIGATION
    await tester.tap(find.byIcon(Icons.account_balance_wallet).last);
    await tester.pumpAndSettle();
    expect(find.text('Salary'), findsWidgets);
    expect(find.text('Status and past 6 months'), findsOneWidget);
    expect(find.text('Net pay • Credited 31 Oct 2026'), findsOneWidget);

    // Scroll to and tap a month bar in past 6 months to view payslip bottom sheet
    await tester.ensureVisible(find.text('May'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('May'));
    await tester.pumpAndSettle();
    expect(find.text('Payslip • May 2026'), findsOneWidget);
    expect(find.text('Close Payslip'), findsOneWidget);
    await tester.tap(find.text('Close Payslip'));
    await tester.pumpAndSettle();

    // Scroll to and tap "Download payslip" button
    await tester.ensureVisible(find.text('Download payslip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Download payslip'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Payslip PDF download is not available'),
        findsOneWidget);

    // 3. LEAVE TAB NAVIGATION & LEAVE APPLICATION
    await tester.tap(find.byIcon(Icons.calendar_month).last);
    await tester.pumpAndSettle();
    expect(find.text('Leave Management'), findsOneWidget);
    expect(find.text('12 left'), findsOneWidget);

    // Try submit without required fields to test validation
    await tester.ensureVisible(find.text('Submit request'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit request'));
    await tester.pumpAndSettle();
    expect(find.text('Please select both From and To dates.'), findsOneWidget);

    // Apply leave directly through appState or pickers and verify reactive update
    appState.applyLeave(
      type: 'Sick',
      dates: '10–12 Nov 2026',
      reason: 'Doctor prescribed rest',
    );
    await tester.pumpAndSettle();
    expect(find.text('Sick Leave'), findsWidgets);
    expect(find.text('10–12 Nov 2026'), findsOneWidget);
    expect(find.text('Doctor prescribed rest'), findsOneWidget);

    // 4. ATTENDANCE TAB & CHECK-OUT / CHECK-IN TOGGLE
    await tester.tap(find.byIcon(Icons.access_time).last);
    await tester.pumpAndSettle();
    expect(find.text('Attendance'), findsWidgets);
    expect(find.text('Attendance Summary'), findsOneWidget);
    expect(find.text('Check out'), findsOneWidget);

    // Tap Check Out
    await tester.ensureVisible(find.text('Check out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check out'));
    await tester.pumpAndSettle();
    expect(find.text('Check in'), findsOneWidget);
    expect(appState.isCheckedIn, isFalse);

    // Switch to Home screen to confirm reactive update on Home Today Card
    await tester.tap(find.byIcon(Icons.home));
    await tester.pumpAndSettle();
    expect(find.textContaining('Checked out '), findsWidgets);

    // Go back to Attendance and tap Check In
    await tester.tap(find.byIcon(Icons.access_time).last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Check in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check in'));
    await tester.pumpAndSettle();
    expect(find.text('Check out'), findsOneWidget);
    expect(appState.isCheckedIn, isTrue);

    // 5. MORE SCREEN & SUB-SCREENS
    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();
    expect(find.text('More Services'), findsOneWidget);

    // Open Polls & Announcements
    await tester.tap(find.text('Polls & Announcements'));
    await tester.pumpAndSettle();
    expect(find.text('Polls & Notices'), findsOneWidget);
    expect(find.text('Annual dinner venue?'), findsOneWidget);

    // Vote in the live poll
    await tester.tap(find.text('Pearl Continental'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Thanks for voting'), findsWidgets);
    // Pop back
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Outdoor Activity
    await tester.tap(find.text('Outdoor Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Check in at location'), findsOneWidget);
    await tester.tap(find.text('Check in at location'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Checked in •'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Case Management
    await tester.tap(find.text('Case Management'));
    await tester.pumpAndSettle();
    expect(find.text('+ Raise a new case'), findsOneWidget);
    // Tap raise a new case
    await tester.tap(find.text('+ Raise a new case'));
    await tester.pumpAndSettle();
    expect(find.text('Raise a New Support Case'), findsOneWidget);

    // Enter title and description
    await tester.enterText(
      find.widgetWithText(TextField, 'e.g. Monitor display flickering'),
      'Replacement mouse required',
    );
    await tester.enterText(
      find.widgetWithText(TextField,
          'Describe what happened and where assistance is needed...'),
      'Left click button intermittently fails during coding.',
    );
    await tester.tap(find.text('Submit Case'));
    await tester.pumpAndSettle();
    expect(find.text('Replacement mouse required'), findsOneWidget);
    expect(find.text('IT-105'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open My Profile
    await tester.ensureVisible(find.text('My Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Ahmed Raza'), findsOneWidget);
    expect(find.text('Edit profile'), findsOneWidget);

    // Edit profile
    await tester.ensureVisible(find.text('Edit profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Personal Details'), findsOneWidget);
    // Change name to "Ahmed Ali Raza"
    await tester.enterText(
      find.widgetWithText(TextField, 'Ahmed Raza'),
      'Ahmed Ali Raza',
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Ahmed Ali Raza'), findsOneWidget);

    // Tap Documents card
    await tester
        .ensureVisible(find.text('CNIC • Offer letter • Tax certificate'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CNIC • Offer letter • Tax certificate'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.textContaining('Document viewing is not available'),
      findsOneWidget,
    );
    await tester.pumpAndSettle();

    // Pop back to More and switch to Home
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.home));
    await tester.pumpAndSettle();
    // Verify first name greeting updated!
    expect(find.textContaining(', Ahmed'), findsOneWidget);
  });
}
