import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../models/order.dart';
import '../services/shop_data.dart';
import '../widgets/messages.dart';
import '../widgets/price_summary.dart';
import '../widgets/status_chip.dart';

class OrderDetailsScreen extends StatefulWidget {
  final Order order;
  final ShopData shop;

  const OrderDetailsScreen({
    super.key,
    required this.order,
    required this.shop,
  });

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  Future<void> _cancelOrder() async {
    final confirmed = await askToConfirm(
      context,
      title: 'Cancel this order?',
      message: 'Order ${widget.order.id} will not be delivered.',
      confirmText: 'Cancel order',
    );
    if (confirmed) await _changeStatus(Order.cancelled);
  }

  Future<void> _changeStatus(String status) async {
    await widget.shop.changeOrderStatus(widget.order, status);
    if (!mounted) return;
    setState(() {});
    showMessage(context, 'Order status: $status');
  }

  Future<void> _orderAgain() async {
    await widget.shop.reorder(widget.order);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final titleStyle = Theme.of(context).textTheme.titleLarge;

    return Scaffold(
      appBar: AppBar(title: Text('Order ${order.id}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                formatDate(order.date),
                style: const TextStyle(color: AppTheme.greyText),
              ),
              StatusChip(status: order.status),
            ],
          ),
          const SizedBox(height: 16),
          Text('Delivery', style: titleStyle),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(order.customerName),
                  subtitle: Text(order.phone),
                ),
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(order.address),
                ),
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: Text(order.deliverySlot),
                  subtitle: Text(order.paymentMethod),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Products', style: titleStyle),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (final item in order.items)
                  ListTile(
                    title: Text(item.name),
                    subtitle:
                        Text('${item.quantity} x ${formatPrice(item.price)}'),
                    trailing: Text(
                      formatPrice(item.total),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          PriceSummary(
            subtotal: order.subtotal,
            deliveryFee: order.deliveryFee,
          ),
          const SizedBox(height: 20),
          if (order.status == Order.placed) ...[
            ElevatedButton(
              onPressed: () => _changeStatus(Order.delivered),
              child: const Text('I received my order'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _cancelOrder,
              child: const Text(
                'Cancel order',
                style: TextStyle(color: AppTheme.errorColor),
              ),
            ),
          ] else
            ElevatedButton(
              onPressed: _orderAgain,
              child: const Text('Order again'),
            ),
        ],
      ),
    );
  }
}
