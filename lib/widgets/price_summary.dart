import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';

/// Subtotal, delivery and total (Cart, Checkout and Order details).
class PriceSummary extends StatelessWidget {
  final double subtotal;
  final double deliveryFee;

  const PriceSummary({
    super.key,
    required this.subtotal,
    required this.deliveryFee,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildRow('Subtotal', formatPrice(subtotal)),
        const SizedBox(height: 6),
        _buildRow(
          'Delivery',
          deliveryFee == 0 ? 'Free' : formatPrice(deliveryFee),
        ),
        const Divider(height: 20),
        _buildRow('Total', formatPrice(subtotal + deliveryFee), isBold: true),
      ],
    );
  }

  Widget _buildRow(String label, String value, {bool isBold = false}) {
    final style = TextStyle(
      fontSize: isBold ? 18 : 15,
      fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
      color: isBold ? AppTheme.textColor : AppTheme.greyText,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(label, style: style), Text(value, style: style)],
    );
  }
}
