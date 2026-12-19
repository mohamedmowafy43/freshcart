import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freshcart/core/formatters.dart';
import 'package:freshcart/core/validators.dart';
import 'package:freshcart/data/products_data.dart';
import 'package:freshcart/models/order.dart';
import 'package:freshcart/services/auth_service.dart';
import 'package:freshcart/services/shop_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Validators', () {
    test('email', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('amr@'), isNotNull);
      expect(Validators.email('amr@mail'), isNotNull);
      expect(Validators.email(' amr@mail.com '), isNull);
    });
    test('phone accepts Egyptian mobile numbers only', () {
      expect(Validators.phone('01012345678'), isNull);
      expect(Validators.phone('01512345678'), isNull);
      expect(Validators.phone('01312345678'), isNotNull);
      expect(Validators.phone('0101234567'), isNotNull);
      expect(Validators.phone('abc'), isNotNull);
    });
    test('password, confirm password, name and address', () {
      expect(Validators.password('1234567'), isNotNull);
      expect(Validators.password('12345678'), isNull);
      expect(Validators.confirmPassword('a', 'b'), isNotNull);
      expect(Validators.confirmPassword('same', 'same'), isNull);
      expect(Validators.name('  '), isNotNull);
      expect(Validators.address('short'), isNotNull);
      expect(Validators.address('12 El Nozha St, flat 3'), isNull);
    });
  });

  group('Products', () {
    test('ids are unique, categories exist and images are on disk', () {
      final ids = allProducts.map((product) => product.id).toSet();
      expect(ids.length, allProducts.length);
      for (final product in allProducts) {
        expect(categories, contains(product.category));
        expect(File(product.image).existsSync(), isTrue, reason: product.image);
        if (product.hasDiscount) {
          expect(product.oldPrice, greaterThan(product.price));
        }
      }
    });
    test('filter by category and search text', () {
      expect(filterProducts(allCategory, '').length, allProducts.length);
      expect(filterProducts('Dairy', '').length, 7);
      expect(filterProducts(allCategory, ' APPLE ').length, 2);
      expect(filterProducts('Fruits', 'apple').length, 1);
      expect(filterProducts(allCategory, 'xyz'), isEmpty);
    });
  });

  group('Formatters', () {
    test('price and date', () {
      expect(formatPrice(25), 'EGP 25.00');
      expect(formatDate(DateTime(2026, 12, 20, 13, 5)), '20 Dec 2026, 1:05 PM');
      expect(formatDate(DateTime(2026, 1, 1, 0, 0)), '1 Jan 2026, 12:00 AM');
    });
    test('past delivery slots are not offered', () {
      final morning = getDeliverySlots(DateTime(2026, 12, 20, 8));
      final night = getDeliverySlots(DateTime(2026, 12, 20, 22));
      expect(morning.first, '20 Dec, 10 AM - 12 PM');
      expect(morning.length, 12);
      expect(night.length, 6);
      expect(night.first, '21 Dec, 10 AM - 12 PM');
    });
  });

  group('AuthService', () {
    Future<String?> register() => AuthService.register(
          name: 'Amr Bassem',
          email: 'Amr@Mail.com',
          phone: '01012345678',
          password: 'test-pass-1',
        );

    test('register, login, wrong password and duplicate email', () async {
      expect(await register(), isNull);
      expect((await AuthService.getCurrentUser())!.email, 'amr@mail.com');
      expect(await register(), contains('already exists'));
      expect(await AuthService.login('amr@mail.com', 'wrong-pass'), isNull);
      expect(await AuthService.login('no@mail.com', 'test-pass-1'), isNull);
      expect(await AuthService.login('AMR@mail.com', 'test-pass-1'), isNotNull);
      await AuthService.logout();
      expect(await AuthService.getCurrentUser(), isNull);
    });
    test('the real password is never saved', () async {
      await register();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('users'), isNot(contains('test-pass-1')));
    });
    test('editing the profile keeps the password working', () async {
      await register();
      final user = (await AuthService.getCurrentUser())!;
      await AuthService.updateProfile(user, 'Amr B', '01112345678');
      final again = await AuthService.login('amr@mail.com', 'test-pass-1');
      expect(again!.name, 'Amr B');
      expect(again.phone, '01112345678');
    });
  });

  group('ShopData', () {
    final apples = allProducts[0]; // EGP 54
    final beef = // EGP 272.50
        allProducts.firstWhere((item) => item.name == 'Balady Beef Rib-Eye');

    Future<Order> placeOrder(ShopData shop) => shop.placeOrder(
          customerName: 'Amr',
          phone: '01012345678',
          address: '12 El Nozha St, flat 3',
          deliverySlot: '21 Dec, 10 AM - 12 PM',
          paymentMethod: 'Cash on delivery',
        );

    test('cart totals and delivery fee', () async {
      final shop = ShopData('a');
      expect(shop.deliveryFee, 0);
      await shop.addToCart(apples, 2);
      expect(shop.subtotal, 108);
      expect(shop.total, 133);
      await shop.addToCart(beef, 2); // 108 + 545 = 653
      expect(shop.deliveryFee, 0);
      expect(shop.cartCount, 4);
    });
    test('quantity limits', () async {
      final shop = ShopData('a');
      await shop.addToCart(apples, 99);
      expect(shop.quantityOf(apples), ShopData.maxQuantity);
      await shop.setQuantity(apples, 0);
      expect(shop.cart, isEmpty);
    });
    test('order is saved and loaded again, each user has own data', () async {
      final shop = ShopData('a');
      await shop.addToCart(apples, 2);
      await shop.toggleFavorite(beef);
      final order = await placeOrder(shop);
      expect(shop.cart, isEmpty);
      expect(order.total, 133);

      final reopened = ShopData('a');
      await reopened.load();
      expect(reopened.orders.single.total, 133);
      expect(reopened.isFavorite(beef), isTrue);

      final other = ShopData('b');
      await other.load();
      expect(other.orders, isEmpty);
    });
    test('order ids are different, status change and reorder', () async {
      final shop = ShopData('a');
      await shop.addToCart(apples);
      final first = await placeOrder(shop);
      await shop.addToCart(beef);
      final second = await placeOrder(shop);
      expect(first.id, isNot(second.id));
      expect(shop.orders.first.id, second.id);
      await shop.changeOrderStatus(first, Order.cancelled);
      await shop.reorder(first);
      expect(shop.quantityOf(apples), 1);
      final reopened = ShopData('a');
      await reopened.load();
      expect(reopened.orders.last.status, Order.cancelled);
    });
  });
}
