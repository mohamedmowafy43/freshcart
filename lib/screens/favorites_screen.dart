import 'package:material_ui/material_ui.dart';

import '../data/products_data.dart';
import '../services/shop_data.dart';
import '../widgets/empty_view.dart';
import '../widgets/product_grid.dart';

class FavoritesScreen extends StatefulWidget {
  final ShopData shop;

  const FavoritesScreen({super.key, required this.shop});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  Widget build(BuildContext context) {
    final products = allProducts.where(widget.shop.isFavorite).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My Favorites')),
      body: products.isEmpty
          ? const EmptyView(
              icon: Icons.favorite_border,
              title: 'No favorites yet',
              message: 'Tap the heart on a product to save it here.',
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ProductGrid(
                  products: products,
                  shop: widget.shop,
                  onChanged: () => setState(() {}),
                ),
              ],
            ),
    );
  }
}
