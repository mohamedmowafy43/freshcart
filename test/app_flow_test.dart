import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freshcart/main.dart';
import 'package:freshcart/services/auth_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tests that use the app like a customer does.
void main() {
  // The default test font is much wider than the real one.
  setUpAll(() async {
    final folder = '${Platform.environment['FLUTTER_ROOT']}'
        '/bin/cache/artifacts/material_fonts';
    final roboto = FontLoader('Roboto');
    for (final name in ['roboto-regular.ttf', 'roboto-bold.ttf']) {
      final bytes = await File('$folder/$name').readAsBytes();
      roboto.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await roboto.load();
  });

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> openApp(
    WidgetTester tester, {
    bool loggedIn = true,
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    if (loggedIn) {
      await AuthService.register(
        name: 'Amr Bassem',
        email: 'amr@mail.com',
        phone: '01012345678',
        password: 'test-pass-1',
      );
    }
    final user = await AuthService.getCurrentUser();
    await tester.pumpWidget(FreshCartApp(user: user));
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  testWidgets('login form shows validation errors', (tester) async {
    await openApp(tester, loggedIn: false);
    await tapText(tester, 'Login');
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    await tester.enterText(field('Email'), 'nobody@mail.com');
    await tester.enterText(field('Password'), 'wrong-pass');
    await tapText(tester, 'Login');
    expect(find.text('Wrong email or password'), findsOneWidget);
  });

  testWidgets('register opens the home screen', (tester) async {
    await openApp(tester, loggedIn: false);
    await tapText(tester, 'Create account');
    await tester.enterText(field('Full name'), 'Anas Mohamed');
    await tester.enterText(field('Email'), 'anas@mail.com');
    await tester.enterText(field('Mobile number'), '01112345678');
    await tester.enterText(field('Password'), 'test-pass-1');
    await tester.enterText(field('Confirm password'), 'other');
    await tapText(tester, 'Create account');
    expect(find.text('Passwords do not match'), findsOneWidget);
    await tester.enterText(field('Confirm password'), 'test-pass-1');
    await tapText(tester, 'Create account');
    expect(find.text('Hello, Anas'), findsOneWidget);
  });

  testWidgets('search, category and sort', (tester) async {
    await openApp(tester);
    expect(find.text('53 products'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'apple');
    await tester.pumpAndSettle();
    expect(find.text('2 products'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No products found'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Fruits');
    expect(find.text('7 products'), findsOneWidget);
    await tester.tap(find.text('Sort'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Price: low to high').last);
    await tester.pumpAndSettle();
    final cheap = tester.getTopLeft(find.text('Mandarins'));
    final next = tester.getTopLeft(find.text('Navel Oranges'));
    expect(cheap.dx < next.dx && cheap.dy == next.dy, isTrue);
  });

  testWidgets('full order: details, cart, checkout, cancel, reorder',
      (tester) async {
    await openApp(tester);
    await tapText(tester, 'Red Apples');
    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pumpAndSettle();
    expect(find.text('Add  EGP 108.00'), findsOneWidget);
    await tapText(tester, 'Add  EGP 108.00');

    await tapText(tester, 'Cart');
    expect(find.text('EGP 133.00'), findsOneWidget);
    await tapText(tester, 'Checkout');
    await tapText(tester, 'Place order');
    expect(find.text('Address is required'), findsOneWidget);
    expect(find.text('Choose a delivery time'), findsOneWidget);

    await tester.enterText(field('Address'), '12 El Nozha St, flat 3');
    await tapText(tester, 'Delivery time');
    await tester.tap(find.textContaining('10 AM - 12 PM').last);
    await tester.pumpAndSettle();
    expect(find.text('Address is required'), findsNothing); // fixed errors go
    expect(find.text('Choose a delivery time'), findsNothing);
    await tapText(tester, 'Card on delivery');
    await tapText(tester, 'Place order');
    expect(find.text('Order placed'), findsOneWidget);
    expect(find.text('FC-1001'), findsOneWidget);

    await tapText(tester, 'View my orders');
    expect(find.text('My Orders'), findsOneWidget);
    await tapText(tester, 'FC-1001');
    expect(find.text('Card on delivery'), findsOneWidget);
    await tapText(tester, 'Cancel order');
    await tapText(tester, 'Cancel order'); // confirm in the dialog
    expect(find.text('Cancelled'), findsOneWidget);
    await tapText(tester, 'Order again');
    expect(find.text('My Cart'), findsOneWidget);
    expect(find.text('Red Apples'), findsOneWidget);
  });

  testWidgets('cart can be emptied, minus removes the last piece',
      (tester) async {
    await openApp(tester);
    await tester.tap(find.byTooltip('Add to cart').first);
    await tester.pumpAndSettle();
    await tapText(tester, 'Cart');
    await tester.tap(find.byTooltip('Decrease quantity'));
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsOneWidget);
    await tapText(tester, 'Start shopping');
    await tester.tap(find.byTooltip('Add to cart').first);
    await tester.pumpAndSettle();
    await tapText(tester, 'Cart');
    await tester.tap(find.byTooltip('Empty cart'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Empty cart'));
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('favorites, edit profile and logout', (tester) async {
    await openApp(tester);
    await tester.tap(find.byTooltip('Add to favorites').first);
    await tester.pumpAndSettle();
    await tapText(tester, 'Profile');
    expect(find.text('1 saved'), findsOneWidget);
    await tapText(tester, 'My favorites');
    expect(find.text('Red Apples'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove from favorites'));
    await tester.pumpAndSettle();
    expect(find.text('No favorites yet'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapText(tester, 'Edit profile');
    await tester.enterText(field('Full name'), 'Amr B');
    await tapText(tester, 'Save changes');
    expect(find.text('Amr B'), findsOneWidget);
    await tapText(tester, 'Log out');
    await tapText(tester, 'Log out'); // confirm in the dialog
    expect(find.text('Welcome to FreshCart'), findsOneWidget);
  });

  // Any overflow on these sizes makes the test fail.
  for (final setup in [
    (const Size(320, 568), 1.0),
    (const Size(360, 740), 1.3),
  ]) {
    testWidgets('no overflow on ${setup.$1} with text x${setup.$2}',
        (tester) async {
      await openApp(tester, size: setup.$1, textScale: setup.$2);
      await tapText(tester, 'Balady Bananas');
      await tapText(tester, 'Add  EGP 22.00');
      await tapText(tester, 'Cart');
      await tapText(tester, 'Checkout');
      await tester.enterText(field('Address'), '12 El Nozha St, flat 3');
      await tapText(tester, 'Delivery time');
      await tester.tap(find.textContaining('10 AM - 12 PM').last);
      await tester.pumpAndSettle();
      await tapText(tester, 'Place order');
      await tapText(tester, 'View my orders');
      await tapText(tester, 'FC-1001');
      await tester.scrollUntilVisible(
        find.text('I received my order'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tapText(tester, 'I received my order');
      expect(find.text('Order status: Delivered'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Delivered'), findsOneWidget);
      await tapText(tester, 'Profile');
      expect(tester.takeException(), isNull);
    });
  }
}
