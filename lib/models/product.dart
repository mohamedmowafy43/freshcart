class Product {
  final String id;
  final String name;
  final String category;
  final double price;
  final double? oldPrice; // null = the product has no discount
  final String unit;
  final String image;
  final String description;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.oldPrice,
    required this.unit,
    required this.image,
    required this.description,
  });

  bool get hasDiscount => oldPrice != null;

  int get discountPercent =>
      hasDiscount ? ((1 - price / oldPrice!) * 100).round() : 0;
}
