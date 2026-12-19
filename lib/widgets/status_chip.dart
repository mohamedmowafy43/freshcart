import 'package:material_ui/material_ui.dart';

import '../models/order.dart';

/// Colored label for the order status.
class StatusChip extends StatelessWidget {
  final String status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color background;
    Color textColor;
    switch (status) {
      case Order.delivered:
        background = const Color(0xFFDCFCE7);
        textColor = const Color(0xFF166534);
        break;
      case Order.cancelled:
        background = const Color(0xFFFEE2E2);
        textColor = const Color(0xFF991B1B);
        break;
      default:
        background = const Color(0xFFFFEDD5);
        textColor = const Color(0xFF9A3412);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: textColor,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
