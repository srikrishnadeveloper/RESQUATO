import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_flutter_app/screens/book_service_page.dart';
import 'package:my_flutter_app/screens/fuel_delivery_page.dart';
import 'package:my_flutter_app/screens/login_page.dart';
import 'package:my_flutter_app/screens/registration_page.dart';

void main() {
  testWidgets('login page renders the authentication form', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    expect(find.text('RESQUATO'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text("Don't have an account? Register"), findsOneWidget);
  });

  testWidgets('registration page renders the themed account form', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegistrationPage()));

    expect(find.text('RESQUATO'), findsOneWidget);
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
  });

  testWidgets('fuel delivery requires a fuel type before submission', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: FuelDeliveryPage(username: 'demo')),
    );

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'RS Puram, Coimbatore',
    );
    await tester.enterText(find.byType(TextFormField).at(2), '10');
    await tester.enterText(find.byType(TextFormField).at(3), '500');
    await tester.ensureVisible(find.text('Send Request'));
    await tester.tap(find.text('Send Request'));
    await tester.pump();

    expect(find.text('Please select a fuel type.'), findsOneWidget);
  });

  testWidgets('book service requires a preferred date before submission', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: BookServicePage(username: 'demo')),
    );

    await tester.ensureVisible(find.text('Send Request'));
    await tester.tap(find.text('Send Request'));
    await tester.pump();

    expect(find.text('Please select a preferred date.'), findsOneWidget);
  });
}
