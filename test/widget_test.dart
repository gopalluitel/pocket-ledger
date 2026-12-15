import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_ledger/app.dart';
import 'package:pocket_ledger/data/expense_repository.dart';
import 'package:pocket_ledger/screens/expense_form_screen.dart';
import 'package:pocket_ledger/state/app_state.dart';

void main() {
  Future<AppState> createState() async {
    final state = AppState(repository: InMemoryExpenseRepository());
    await state.load();
    return state;
  }

  void usePhoneSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(1170, 2532); // 390 x 844 logical
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  testWidgets('Get started stays disabled until consent is given',
      (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(ExpenseApp(state: await createState()));

    final button = find.widgetWithText(FilledButton, 'Get started');
    expect(tester.widget<FilledButton>(button).onPressed, isNull);

    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);

    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    // Arrived on the dashboard with bottom navigation.
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Recent expenses'), findsOneWidget);
  });

  testWidgets('Expense form shows friendly validation errors',
      (tester) async {
    usePhoneSize(tester);
    final state = await createState();
    await tester.pumpWidget(
      AppScope(
        state: state,
        child: const MaterialApp(home: ExpenseFormScreen()),
      ),
    );

    await tester.tap(find.widgetWithText(TextButton, 'Save'));
    await tester.pump();

    expect(find.text('Enter a short description'), findsOneWidget);
    expect(find.text('Enter an amount'), findsOneWidget);
    expect(find.text('Choose a category'), findsOneWidget);
  });
}
