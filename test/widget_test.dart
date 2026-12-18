import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_flutter_app/screens/book_service_page.dart';
import 'package:my_flutter_app/screens/fuel_delivery_page.dart';
import 'package:my_flutter_app/screens/login_page.dart';
import 'package:my_flutter_app/screens/registration_page.dart';
import 'package:my_flutter_app/screens/road_service_page.dart';

void main() {
  testWidgets('login page renders the authentication form', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    expect(find.text('RESQUATO'), findsOneWidget);
    expect(find.text('Sign in'), findsWidgets);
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

  testWidgets('fuel delivery validates fuel type inline before submission', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: FuelDeliveryPage(username: 'demo')),
    );

    await tester.ensureVisible(find.text('Send fuel request'));
    await tester.tap(find.text('Send fuel request'));
    await tester.pump();

    expect(find.text('Select petrol or diesel'), findsOneWidget);
  });

  testWidgets('roadside assistance rejects an implausible contact number', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: RoadServicePage(username: 'demo')),
    );

    await tester.ensureVisible(find.byType(TextFormField).first);
    await tester.enterText(
      find.byType(TextFormField).first,
      'Service lane near shell petrol bunk',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '1');
    await tester.ensureVisible(find.text('Send roadside request'));
    await tester.tap(find.text('Send roadside request'));
    await tester.pump();

    expect(find.text('Enter a plausible phone number'), findsOneWidget);
  });

  testWidgets(
    'book service validates preferred date inline before submission',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: BookServicePage(username: 'demo')),
      );

      await tester.ensureVisible(find.text('Send booking request'));
      await tester.tap(find.text('Send booking request'));
      await tester.pump();

      expect(find.text('Choose a preferred date'), findsOneWidget);
    },
  );
}
