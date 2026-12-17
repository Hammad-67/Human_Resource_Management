import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:worknest/main.dart';
import 'package:worknest/state/app_state.dart';

void main() {
  testWidgets('WorkNest App Login and Root Navigation smoke test',
      (WidgetTester tester) async {
    final state = AppState();

    // 1. Initial Unauthenticated View -> Login Screen
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const WorkNestApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('WorkNest'), findsWidgets);
    expect(find.text('Sign in to your workplace account'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);

    // 2. Authenticated View -> RootNavigationScreen
    state.setAuthenticatedForTesting(true);
    await tester.pumpAndSettle();

    expect(find.textContaining(', Ahmed'), findsOneWidget);
    expect(find.text('Salary'), findsWidgets);
    expect(find.text('Leave'), findsWidgets);
  });
}
