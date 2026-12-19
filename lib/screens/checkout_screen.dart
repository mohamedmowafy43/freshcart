import 'package:material_ui/material_ui.dart';

import '../core/formatters.dart';
import '../core/validators.dart';
import '../models/app_user.dart';
import '../services/shop_data.dart';
import '../widgets/price_summary.dart';
import 'order_success_screen.dart';

/// Delivery details form. Placing the order turns the cart into an Order.
class CheckoutScreen extends StatefulWidget {
  final AppUser user;
  final ShopData shop;

  const CheckoutScreen({super.key, required this.user, required this.shop});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const List<String> paymentMethods = [
    'Cash on delivery',
    'Card on delivery',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final List<String> slots = getDeliverySlots(DateTime.now());
  String? selectedSlot;
  String selectedPayment = paymentMethods[0];
  bool isPlacing = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.user.name;
    _phoneController.text = widget.user.phone;
    // Suggest the address of the last order.
    if (widget.shop.orders.isNotEmpty) {
      _addressController.text = widget.shop.orders.first.address;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isPlacing = true); // prevents a second tap
    final order = await widget.shop.placeOrder(
      customerName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      deliverySlot: selectedSlot!,
      paymentMethod: selectedPayment,
    );
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => OrderSuccessScreen(order: order)),
      result: true, // tells CartScreen that the order was placed
    );
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleLarge;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        // After an error, check the field again while the user fixes it.
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Delivery details', style: titleStyle),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                validator: Validators.name,
                decoration: const InputDecoration(
                  labelText: 'Receiver name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
                decoration: const InputDecoration(
                  labelText: 'Mobile number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _addressController,
                maxLines: 2,
                validator: Validators.address,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  hintText: 'Street, building, floor and flat',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Delivery time',
                  prefixIcon: Icon(Icons.schedule),
                ),
                items: [
                  for (final slot in slots)
                    DropdownMenuItem(value: slot, child: Text(slot)),
                ],
                onChanged: (value) => selectedSlot = value,
                validator: (value) =>
                    value == null ? 'Choose a delivery time' : null,
              ),
              const SizedBox(height: 24),
              Text('Payment', style: titleStyle),
              const SizedBox(height: 8),
              RadioGroup<String>(
                groupValue: selectedPayment,
                onChanged: (value) => setState(() => selectedPayment = value!),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final method in paymentMethods)
                        RadioListTile<String>(
                          value: method,
                          title: Text(method),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('Order summary', style: titleStyle),
              const SizedBox(height: 8),
              PriceSummary(
                subtotal: widget.shop.subtotal,
                deliveryFee: widget.shop.deliveryFee,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: isPlacing ? null : _placeOrder,
                child: Text(isPlacing ? 'Please wait...' : 'Place order'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
