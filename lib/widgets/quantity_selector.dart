import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';

/// Minus button, number, plus button.
class QuantitySelector extends StatelessWidget {
  final int quantity;
  final VoidCallback? onMinus; // null = the button is disabled
  final VoidCallback? onPlus;

  const QuantitySelector({
    super.key,
    required this.quantity,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.lightGreen,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Decrease quantity',
            onPressed: onMinus,
            icon: const Icon(Icons.remove, size: 20),
          ),
          SizedBox(
            width: 26,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            tooltip: 'Increase quantity',
            onPressed: onPlus,
            icon: const Icon(Icons.add, size: 20),
          ),
        ],
      ),
    );
  }
}
