import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../models/order.dart';

class OrderSuccessScreen extends StatelessWidget {
  final Order order;

  const OrderSuccessScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 56,
                  backgroundColor: AppTheme.lightGreen,
                  child: Icon(
                    Icons.check_rounded,
                    size: 72,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Order placed',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Thank you, ${order.customerName}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppTheme.greyText,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 24),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.receipt_long_outlined),
                        title: const Text('Order number'),
                        subtitle: Text(order.id),
                      ),
                      ListTile(
                        leading: const Icon(Icons.schedule),
                        title: const Text('Delivery time'),
                        subtitle: Text(order.deliverySlot),
                      ),
                      ListTile(
                        leading: const Icon(Icons.payments_outlined),
                        title: Text(order.paymentMethod),
                        subtitle: Text(formatPrice(order.total)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('View my orders'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
