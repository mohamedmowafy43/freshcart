/// Small functions that turn values into text for the screens.
String formatPrice(double price) => 'EGP ${price.toStringAsFixed(2)}';

String formatDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour < 12 ? 'AM' : 'PM';
  return '${date.day} ${months[date.month - 1]} ${date.year}, '
      '$hour:$minute $period';
}

/// Delivery times the customer can choose from.
/// A slot for today is shown only if it starts at least one hour from now.
List<String> getDeliverySlots(DateTime now) {
  const startHours = [10, 12, 14, 16, 18, 20];
  const labels = [
    '10 AM - 12 PM',
    '12 PM - 2 PM',
    '2 PM - 4 PM',
    '4 PM - 6 PM',
    '6 PM - 8 PM',
    '8 PM - 10 PM',
  ];
  final List<String> slots = [];
  for (int i = 0; i < startHours.length; i++) {
    if (startHours[i] > now.hour + 1) slots.add('Today, ${labels[i]}');
  }
  for (final label in labels) {
    slots.add('Tomorrow, $label');
  }
  return slots;
}
