import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../screens/product_details_screen.dart';
import '../services/shop_data.dart';
import 'messages.dart';
import 'product_card.dart';

/// Two-column grid of products, used by Home and Favorites.
class ProductGrid extends StatelessWidget {
  final List<Product> products;
  final ShopData shop;
  final VoidCallback onChanged; // tells the parent to call setState()

  const ProductGrid({
    super.key,
    required this.products,
    required this.shop,
    required this.onChanged,
  });

  void _addToCart(BuildContext context, Product product) {
    if (shop.quantityOf(product) >= ShopData.maxQuantity) {
      showMessage(context, 'The maximum is ${ShopData.maxQuantity} per product');
      return;
    }
    shop.addToCart(product);
    onChanged();
    showMessage(context, '${product.name} added to cart');
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      // The grid is inside a ListView, so the ListView does the scrolling.
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 250,
      ),
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductCard(
          product: product,
          isFavorite: shop.isFavorite(product),
          quantityInCart: shop.quantityOf(product),
          onAdd: () => _addToCart(context, product),
          onFavorite: () {
            shop.toggleFavorite(product);
            onChanged();
          },
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    ProductDetailsScreen(product: product, shop: shop),
              ),
            );
            onChanged(); // the cart or favorites may have changed
          },
        );
      },
    );
  }
}
