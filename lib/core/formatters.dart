/// Small functions that turn values into text for the screens.
const List<String> months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String formatPrice(double price) => 'EGP ${price.toStringAsFixed(2)}';

/// Example: 20 Dec
String formatDay(DateTime date) => '${date.day} ${months[date.month - 1]}';

/// Example: 20 Dec 2026, 1:20 PM
String formatDate(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour < 12 ? 'AM' : 'PM';
  return '${formatDay(date)} ${date.year}, $hour:$minute $period';
}

/// Delivery times for today and tomorrow.
/// The date is written, not "tomorrow", so it stays correct in old orders.
/// A slot for today is shown only if it starts more than one hour from now.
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
  final today = formatDay(now);
  final tomorrow = formatDay(DateTime(now.year, now.month, now.day + 1));
  final List<String> slots = [];
  for (int i = 0; i < startHours.length; i++) {
    if (startHours[i] > now.hour + 1) slots.add('$today, ${labels[i]}');
  }
  for (final label in labels) {
    slots.add('$tomorrow, $label');
  }
  return slots;
}
