import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../models/product.dart';

/// One product in the grid (Home and Favorites screens).
class ProductCard extends StatelessWidget {
  final Product product;
  final bool isFavorite;
  final int quantityInCart;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  final VoidCallback onFavorite;

  const ProductCard({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.quantityInCart,
    required this.onTap,
    required this.onAdd,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildImage()),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    product.unit,
                    style: const TextStyle(
                      color: AppTheme.greyText,
                      fontSize: 13,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(child: _buildPrice()),
                      _buildAddButton(),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: double.infinity,
          color: AppTheme.lightGreen,
          padding: const EdgeInsets.all(18),
          child: Image.asset(product.image, fit: BoxFit.contain),
        ),
        if (product.hasDiscount)
          Positioned(
            left: 10,
            top: 10,
            child: DiscountBadge(percent: product.discountPercent),
          ),
        Positioned(
          right: 0,
          top: 0,
          child: IconButton(
            tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
            onPressed: onFavorite,
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : AppTheme.greyText,
              size: 22,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPrice() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            formatPrice(product.price),
            style: const TextStyle(
              color: AppTheme.primaryColor,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        if (product.hasDiscount)
          Text(
            formatPrice(product.oldPrice!),
            style: const TextStyle(
              color: AppTheme.greyText,
              fontSize: 12,
              decoration: TextDecoration.lineThrough,
            ),
          ),
      ],
    );
  }

  Widget _buildAddButton() {
    return Badge(
      isLabelVisible: quantityInCart > 0,
      label: Text('$quantityInCart'),
      backgroundColor: const Color(0xFFC2410C),
      child: IconButton.filled(
        tooltip: 'Add to cart',
        onPressed: onAdd,
        icon: const Icon(Icons.add),
      ),
    );
  }
}

class DiscountBadge extends StatelessWidget {
  final int percent;

  const DiscountBadge({super.key, required this.percent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFC2410C),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '-$percent%',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
