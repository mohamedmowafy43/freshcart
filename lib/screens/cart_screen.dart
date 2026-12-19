import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../models/app_user.dart';
import '../models/product.dart';
import '../services/shop_data.dart';
import '../widgets/empty_view.dart';
import '../widgets/messages.dart';
import '../widgets/price_summary.dart';
import '../widgets/quantity_selector.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  final AppUser user;
  final ShopData shop;
  final VoidCallback onChanged;
  final VoidCallback onStartShopping;
  final VoidCallback onOrderPlaced;

  const CartScreen({
    super.key,
    required this.user,
    required this.shop,
    required this.onChanged,
    required this.onStartShopping,
    required this.onOrderPlaced,
  });

  Future<void> _clearCart(BuildContext context) async {
    final confirmed = await askToConfirm(
      context,
      title: 'Empty the cart?',
      message: 'All products will be removed from your cart.',
      confirmText: 'Empty cart',
    );
    if (!confirmed) return;
    await shop.clearCart();
    onChanged();
  }

  Future<void> _openCheckout(BuildContext context) async {
    // CheckoutScreen returns true after the order is placed.
    final ordered = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutScreen(user: user, shop: shop),
      ),
    );
    onChanged();
    if (ordered == true) onOrderPlaced();
  }

  @override
  Widget build(BuildContext context) {
    final products = shop.cartProducts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        actions: [
          if (products.isNotEmpty)
            IconButton(
              tooltip: 'Empty cart',
              onPressed: () => _clearCart(context),
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: products.isEmpty ? _buildEmpty() : _buildCart(context, products),
    );
  }

  Widget _buildEmpty() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const EmptyView(
          icon: Icons.shopping_cart_outlined,
          title: 'Your cart is empty',
          message: 'Add products from the Home screen to start your order.',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: ElevatedButton(
            onPressed: onStartShopping,
            child: const Text('Start shopping'),
          ),
        ),
      ],
    );
  }

  Widget _buildCart(BuildContext context, List<Product> products) {
    final missing = ShopData.freeDeliveryFrom - shop.subtotal;
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            itemBuilder: (context, index) => _buildItem(products[index]),
          ),
        ),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (missing > 0) ...[
                Text(
                  'Add ${formatPrice(missing)} more for free delivery',
                  style: const TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              PriceSummary(
                subtotal: shop.subtotal,
                deliveryFee: shop.deliveryFee,
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () => _openCheckout(context),
                child: const Text('Checkout'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildItem(Product product) {
    final quantity = shop.quantityOf(product);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.lightGreen,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Image.asset(product.image),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    product.unit,
                    style: const TextStyle(color: AppTheme.greyText),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatPrice(product.price * quantity),
                    style: const TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            QuantitySelector(
              quantity: quantity,
              onMinus: () {
                shop.setQuantity(product, quantity - 1); // 0 removes it
                onChanged();
              },
              onPlus: quantity < ShopData.maxQuantity
                  ? () {
                      shop.setQuantity(product, quantity + 1);
                      onChanged();
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
