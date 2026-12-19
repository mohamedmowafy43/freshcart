import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../models/product.dart';
import '../services/shop_data.dart';
import '../widgets/messages.dart';
import '../widgets/product_card.dart';
import '../widgets/quantity_selector.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product product;
  final ShopData shop;

  const ProductDetailsScreen({
    super.key,
    required this.product,
    required this.shop,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int quantity = 1;

  void _addToCart() {
    final inCart = widget.shop.quantityOf(widget.product);
    if (inCart + quantity > ShopData.maxQuantity) {
      showMessage(
        context,
        'The maximum is ${ShopData.maxQuantity} per product. '
        'You already have $inCart in the cart.',
        isError: true,
      );
      return;
    }
    widget.shop.addToCart(widget.product, quantity);
    showMessage(context, '$quantity x ${widget.product.name} added to cart');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final isFavorite = widget.shop.isFavorite(product);

    return Scaffold(
      appBar: AppBar(
        title: Text(product.category),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
            onPressed: () {
              widget.shop.toggleFavorite(product);
              setState(() {});
            },
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : null,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Stack(
            children: [
              Container(
                height: 280,
                width: double.infinity,
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: AppTheme.lightGreen,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Image.asset(product.image, fit: BoxFit.contain),
              ),
              if (product.hasDiscount)
                Positioned(
                  left: 16,
                  top: 16,
                  child: DiscountBadge(percent: product.discountPercent),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(product.name, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(
            product.unit,
            style: const TextStyle(color: AppTheme.greyText, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                formatPrice(product.price),
                style: const TextStyle(
                  color: AppTheme.primaryColor,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 10),
              if (product.hasDiscount)
                Text(
                  formatPrice(product.oldPrice!),
                  style: const TextStyle(
                    color: AppTheme.greyText,
                    fontSize: 16,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Description', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            product.description,
            style: const TextStyle(fontSize: 16, height: 1.5),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              QuantitySelector(
                quantity: quantity,
                onMinus: quantity > 1 ? () => setState(() => quantity--) : null,
                onPlus: quantity < ShopData.maxQuantity
                    ? () => setState(() => quantity++)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _addToCart,
                  child: FittedBox(
                    child: Text('Add  ${formatPrice(product.price * quantity)}'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
