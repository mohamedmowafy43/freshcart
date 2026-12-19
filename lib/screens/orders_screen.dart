import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../models/order.dart';
import '../services/shop_data.dart';
import '../widgets/empty_view.dart';
import '../widgets/status_chip.dart';
import 'order_details_screen.dart';

class OrdersScreen extends StatelessWidget {
  final ShopData shop;
  final VoidCallback onChanged;
  final VoidCallback onReorder;

  const OrdersScreen({
    super.key,
    required this.shop,
    required this.onChanged,
    required this.onReorder,
  });

  Future<void> _openOrder(BuildContext context, Order order) async {
    // OrderDetailsScreen returns true when the user taps "Order again".
    final reordered = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => OrderDetailsScreen(order: order, shop: shop),
      ),
    );
    onChanged();
    if (reordered == true) onReorder();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: shop.orders.isEmpty
          ? const EmptyView(
              icon: Icons.receipt_long_outlined,
              title: 'No orders yet',
              message: 'Your orders will appear here after checkout.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: shop.orders.length,
              itemBuilder: (context, index) =>
                  _buildOrder(context, shop.orders[index]),
            ),
    );
  }

  Widget _buildOrder(BuildContext context, Order order) {
    final items = order.itemCount == 1 ? '1 item' : '${order.itemCount} items';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        onTap: () => _openOrder(context, order),
        title: Text(
          order.id,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${formatDate(order.date)}\n$items, ${formatPrice(order.total)}',
          style: const TextStyle(color: AppTheme.greyText, height: 1.5),
        ),
        trailing: StatusChip(status: order.status),
      ),
    );
  }
}
