import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../services/shop_data.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';

/// Holds the bottom navigation bar and the shared data (ShopData).
/// The four tabs receive the same ShopData object and call [refresh]
/// after they change it.
class MainScreen extends StatefulWidget {
  final AppUser user;

  const MainScreen({super.key, required this.user});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final ShopData shop;
  late AppUser user;
  int currentIndex = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    user = widget.user;
    shop = ShopData(user.email);
    _loadData();
  }

  Future<void> _loadData() async {
    await shop.load();
    if (!mounted) return;
    setState(() => isLoading = false);
  }

  void refresh() => setState(() {});

  void openTab(int index) {
    // A visible message would cover the Checkout button in the cart.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final List<Widget> screens = [
      HomeScreen(user: user, shop: shop, onChanged: refresh),
      CartScreen(
        user: user,
        shop: shop,
        onChanged: refresh,
        onStartShopping: () => openTab(0),
        onOrderPlaced: () => openTab(2),
      ),
      OrdersScreen(
        shop: shop,
        onChanged: refresh,
        onReorder: () => openTab(1),
      ),
      ProfileScreen(
        user: user,
        shop: shop,
        onChanged: refresh,
        onUserUpdated: (newUser) => setState(() => user = newUser),
      ),
    ];

    return Scaffold(
      body: screens[currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: openTab,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            activeIcon: Icon(Icons.storefront),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Badge(
              isLabelVisible: shop.cartCount > 0,
              label: Text('${shop.cartCount}'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            label: 'Cart',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
