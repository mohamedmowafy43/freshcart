import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../data/products_data.dart';
import '../models/app_user.dart';
import '../models/product.dart';
import '../services/shop_data.dart';
import '../widgets/empty_view.dart';
import '../widgets/product_grid.dart';

/// Browse products: search, categories, sorting and the product grid.
class HomeScreen extends StatefulWidget {
  final AppUser user;
  final ShopData shop;
  final VoidCallback onChanged;

  const HomeScreen({
    super.key,
    required this.user,
    required this.shop,
    required this.onChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> sortOptions = [
    'Default',
    'Price: low to high',
    'Price: high to low',
    'Name: A to Z',
  ];

  final TextEditingController _searchController = TextEditingController();
  String selectedCategory = allCategory;
  String selectedSort = sortOptions[0];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> getVisibleProducts() {
    final products = filterProducts(selectedCategory, _searchController.text);
    switch (selectedSort) {
      case 'Price: low to high':
        products.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'Price: high to low':
        products.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'Name: A to Z':
        products.sort((a, b) => a.name.compareTo(b.name));
        break;
    }
    return products;
  }

  @override
  Widget build(BuildContext context) {
    final products = getVisibleProducts();
    final firstName = widget.user.name.split(' ').first;
    final isSearching = _searchController.text.trim().isNotEmpty;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Hello, $firstName',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const Text(
            'What do you need today?',
            style: TextStyle(color: AppTheme.greyText, fontSize: 15),
          ),
          const SizedBox(height: 16),
          _buildSearchField(),
          const SizedBox(height: 16),
          if (!isSearching) ...[
            _buildBanner(),
            const SizedBox(height: 16),
          ],
          _buildCategories(),
          const SizedBox(height: 8),
          _buildListHeader(products.length),
          const SizedBox(height: 8),
          if (products.isEmpty)
            const EmptyView(
              icon: Icons.search_off,
              title: 'No products found',
              message: 'Try another word or choose another category.',
            )
          else
            ProductGrid(
              products: products,
              shop: widget.shop,
              onChanged: widget.onChanged,
            ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() {}), // filter while typing
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search for products',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchController.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                onPressed: () => setState(() => _searchController.clear()),
                icon: const Icon(Icons.close),
              ),
      ),
    );
  }

  Widget _buildBanner() {
    return SizedBox(
      height: 132,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppTheme.darkGreen,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const Positioned(
            right: 20,
            top: 18,
            child: Icon(Icons.delivery_dining, color: Colors.white, size: 96),
          ),
          Positioned(
            left: 20,
            top: 0,
            bottom: 0,
            right: 124,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Free delivery',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'On orders from ${formatPrice(ShopData.freeDeliveryFrom)}',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category == selectedCategory;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(category),
              selected: isSelected,
              showCheckmark: false,
              selectedColor: AppTheme.primaryColor,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textColor,
              ),
              onSelected: (value) => setState(() => selectedCategory = category),
            ),
          );
        },
      ),
    );
  }

  Widget _buildListHeader(int count) {
    return Row(
      children: [
        Expanded(
          child: Text(
            count == 1 ? '1 product' : '$count products',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        PopupMenuButton<String>(
          tooltip: 'Sort products',
          initialValue: selectedSort,
          onSelected: (value) => setState(() => selectedSort = value),
          itemBuilder: (context) => [
            for (final option in sortOptions)
              PopupMenuItem(value: option, child: Text(option)),
          ],
          child: const Padding(
            padding: EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(Icons.sort, color: AppTheme.primaryColor),
                SizedBox(width: 4),
                Text('Sort', style: TextStyle(color: AppTheme.primaryColor)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
