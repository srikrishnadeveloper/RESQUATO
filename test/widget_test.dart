import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resquato/screens/book_service_page.dart';
import 'package:resquato/screens/fuel_delivery_page.dart';
import 'package:resquato/screens/login_page.dart';
import 'package:resquato/screens/registration_page.dart';
import 'package:resquato/screens/road_service_page.dart';
import 'package:resquato/roadside_validation.dart';
import 'package:resquato/demo_mode.dart';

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

  testWidgets('demo registration disables impossible account creation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: RegistrationPage(demoMode: true)),
    );

    expect(
      find.text(
        'Demo build: account creation is disabled. Use the prefilled sign-in instead.',
      ),
      findsOneWidget,
    );
    expect(find.text('Registration disabled in demo'), findsOneWidget);

    final button = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Registration disabled in demo'),
    );
    expect(button.onPressed, isNull);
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

  test('roadside input validation accepts broad vehicle boundaries', () {
    expect(RoadsideInputValidation.fuelQuantity('0.5'), isNull);
    expect(RoadsideInputValidation.fuelQuantity('20'), isNull);
    expect(RoadsideInputValidation.fuelQuantity('200'), isNull);

    expect(RoadsideInputValidation.fuelQuantity('0'), isNotNull);
    expect(RoadsideInputValidation.fuelQuantity('0.49'), isNotNull);
    expect(RoadsideInputValidation.fuelQuantity('-1'), isNotNull);
    expect(RoadsideInputValidation.fuelQuantity('200.01'), isNotNull);
    expect(RoadsideInputValidation.fuelQuantity('99999'), isNotNull);
    expect(RoadsideInputValidation.fuelQuantity('abc'), isNotNull);
    expect(RoadsideInputValidation.fuelQuantity('NaN'), isNotNull);

    expect(RoadsideInputValidation.paymentEstimate(''), isNull);
    expect(RoadsideInputValidation.paymentEstimate('1'), isNull);
    expect(RoadsideInputValidation.paymentEstimate('50000'), isNull);
    expect(RoadsideInputValidation.paymentEstimate('0'), isNotNull);
    expect(RoadsideInputValidation.paymentEstimate('-1'), isNotNull);
    expect(RoadsideInputValidation.paymentEstimate('50000.01'), isNotNull);
    expect(RoadsideInputValidation.paymentEstimate('abc'), isNotNull);
    expect(RoadsideInputValidation.paymentEstimate('Infinity'), isNotNull);
  });

  test('fetched coordinates only match unedited fetched location evidence', () {
    const fetched = '12.97160, 77.59460';

    expect(
      RoadsideInputValidation.locationTextMatchesFetchedEvidence(
        currentLocationText: fetched,
        fetchedLocationText: fetched,
      ),
      isTrue,
    );
    expect(
      RoadsideInputValidation.locationTextMatchesFetchedEvidence(
        currentLocationText: '$fetched near the blue car',
        fetchedLocationText: fetched,
      ),
      isFalse,
    );
    expect(
      RoadsideInputValidation.locationTextMatchesFetchedEvidence(
        currentLocationText: 'different landmark',
        fetchedLocationText: fetched,
      ),
      isFalse,
    );
    expect(
      RoadsideInputValidation.locationTextMatchesFetchedEvidence(
        currentLocationText: '$fetched ',
        fetchedLocationText: fetched,
      ),
      isFalse,
    );
    expect(
      RoadsideInputValidation.locationTextMatchesFetchedEvidence(
        currentLocationText: fetched,
        fetchedLocationText: null,
      ),
      isFalse,
    );
  });

  testWidgets('impossible fuel quantity does not enter dispatch review', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: FuelDeliveryPage(username: 'demo')),
    );

    await tester.enterText(
      find.byType(TextFormField).first,
      'NH-48 near Hosur toll gate',
    );
    await tester.tap(find.text('Petrol'));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Fuel quantity'),
      '99999',
    );
    await tester.ensureVisible(find.text('Send fuel request'));
    await tester.tap(find.text('Send fuel request'));
    await tester.pump();

    expect(find.text('Use 0.5–200 litres'), findsOneWidget);
    expect(find.textContaining('quantity needs correction'), findsOneWidget);
    expect(find.textContaining('99999 L'), findsNothing);
    expect(find.text('Fuel delivery received'), findsNothing);
  });

  test('demo trail reset removes user-created updates only', () {
    final baselineLength = demoStatusUpdates.value.length;
    const marker = 'unit-test sensitive location marker';

    recordDemoStatus(
      'Fuel delivery received · Petrol · 20 L · $marker',
      serviceType: 'fuel',
    );
    expect(
      demoStatusUpdates.value.any(
        (update) => update['status_message'].toString().contains(marker),
      ),
      isTrue,
    );

    resetDemoStatusUpdates();

    expect(demoStatusUpdates.value, hasLength(baselineLength));
    expect(
      demoStatusUpdates.value.any(
        (update) => update['status_message'].toString().contains(marker),
      ),
      isFalse,
    );
    expect(
      demoStatusUpdates.value.any(
        (update) =>
            update['status_message'] == 'Roadside assistance team assigned',
      ),
      isTrue,
    );
  });

  group('phone validation exactness', () {
    test('accepts plausible contact numbers', () {
      expect(RoadsideInputValidation.phoneNumber('+91 98765 43210'), isNull);
      expect(RoadsideInputValidation.phoneNumber('9876543210'), isNull);
      expect(RoadsideInputValidation.phoneNumber('(044) 2851 2345'), isNull);
    });

    test('rejects impossible contact numbers', () {
      expect(RoadsideInputValidation.phoneNumber(''), isNotNull);
      expect(RoadsideInputValidation.phoneNumber('123'), isNotNull);
      expect(RoadsideInputValidation.phoneNumber('9' * 20), isNotNull);
      expect(RoadsideInputValidation.phoneNumber('call me maybe'), isNotNull);
      expect(RoadsideInputValidation.phoneNumber('+91-98abc65432'), isNotNull);
    });

    test('boundary lengths are exact', () {
      expect(RoadsideInputValidation.phoneNumber('1' * 6), isNotNull);
      expect(RoadsideInputValidation.phoneNumber('1' * 7), isNull);
      expect(RoadsideInputValidation.phoneNumber('1' * 15), isNull);
      expect(RoadsideInputValidation.phoneNumber('1' * 16), isNotNull);
    });
  });
}
