import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// PRODUCT MODEL
class Product {
  final int id;
  final String name;
  final double price;
  final IconData icon;
  final String category;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.icon,
    required this.category,
  });
}

// LOCAL PRODUCT LIST
const List<Product> products = [
  Product(
    id: 1,
    name: 'Laptop',
    price: 65000,
    icon: Icons.laptop_mac,
    category: 'Electronics',
  ),
  Product(
    id: 2,
    name: 'Smartphone',
    price: 25000,
    icon: Icons.smartphone,
    category: 'Electronics',
  ),
  Product(
    id: 3,
    name: 'Headphones',
    price: 2500,
    icon: Icons.headphones,
    category: 'Electronics',
  ),
  Product(
    id: 4,
    name: 'Watch',
    price: 1800,
    icon: Icons.watch,
    category: 'Accessories',
  ),
  Product(
    id: 5,
    name: 'Backpack',
    price: 1200,
    icon: Icons.backpack,
    category: 'Accessories',
  ),
  Product(
    id: 6,
    name: 'Shoes',
    price: 2200,
    icon: Icons.directions_run,
    category: 'Fashion',
  ),
  Product(
    id: 7,
    name: 'Camera',
    price: 15000,
    icon: Icons.camera_alt,
    category: 'Electronics',
  ),
  Product(
    id: 8,
    name: 'Sunglasses',
    price: 800,
    icon: Icons.remove_red_eye,
    category: 'Fashion',
  ),
];

// PROVIDER CLASS
class CartProvider extends ChangeNotifier {
  final Map<int, int> _cartItems = {};

  String _searchQuery = '';
  String _selectedCategory = 'All';

  Map<int, int> get cartItems => _cartItems;

  String get searchQuery => _searchQuery;

  String get selectedCategory => _selectedCategory;

  int get totalItems {
    return _cartItems.values.fold(0, (sum, qty) => sum + qty);
  }

  double get subtotal {
    double total = 0;

    _cartItems.forEach((id, quantity) {
      final product = products.firstWhere((p) => p.id == id);
      total += product.price * quantity;
    });

    return total;
  }

  double get discount {
    return subtotal > 2000 ? subtotal * 0.10 : 0;
  }

  double get finalTotal {
    return subtotal - discount;
  }

  List<Product> get filteredProducts {
    return products.where((product) {
      final matchesSearch = product.name
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());

      final matchesCategory = _selectedCategory == 'All' ||
          product.category == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void addToCart(Product product) {
    _cartItems[product.id] =
        (_cartItems[product.id] ?? 0) + 1;
    notifyListeners();
  }

  void increaseQuantity(int id) {
    if (_cartItems.containsKey(id)) {
      _cartItems[id] = _cartItems[id]! + 1;
      notifyListeners();
    }
  }

  void decreaseQuantity(int id) {
    if (!_cartItems.containsKey(id)) return;

    if (_cartItems[id]! > 1) {
      _cartItems[id] = _cartItems[id]! - 1;
    } else {
      _cartItems.remove(id);
    }

    notifyListeners();
  }

  void removeFromCart(int id) {
    _cartItems.remove(id);
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }
}

// MAIN FUNCTION
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => CartProvider(),
      child: const MyApp(),
    ),
  );
}

// MAIN APP
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shopping Cart',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
        useMaterial3: true,
      ),
      home: const ProductListScreen(),
    );
  }
}

// PRODUCT LIST SCREEN
class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    const categories = [
      'All',
      'Electronics',
      'Accessories',
      'Fashion',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Shopping Store',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Badge(
              label: Text('${cart.totalItems}'),
              child: const Icon(Icons.shopping_cart),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CartScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 10),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: cart.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: categories.map((category) {
                final selected =
                    cart.selectedCategory == category;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    onSelected: (_) {
                      cart.setCategory(category);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          Expanded(
            child: cart.filteredProducts.isEmpty
                ? const Center(
              child: Text('No products found'),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: cart.filteredProducts.length,
              itemBuilder: (context, index) {
                final product =
                cart.filteredProducts[index];

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding:
                    const EdgeInsets.all(12),

                    leading: CircleAvatar(
                      radius: 28,
                      backgroundColor:
                      Colors.deepPurple.shade100,
                      child: Icon(
                        product.icon,
                        color: Colors.deepPurple,
                        size: 28,
                      ),
                    ),

                    title: Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    subtitle: Text(
                      '৳${product.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    trailing: ElevatedButton(
                      onPressed: () {
                        cart.addToCart(product);

                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                '${product.name} added to cart',
                              ),
                              duration:
                              const Duration(seconds: 1),
                            ),
                          );
                      },
                      child: const Text('Add'),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CartScreen(),
            ),
          );
        },
        icon: const Icon(Icons.shopping_cart),
        label: Text('Cart (${cart.totalItems})'),
      ),
    );
  }
}

// CART SCREEN
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Shopping Cart'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          if (cart.totalItems > 0)
            IconButton(
              tooltip: 'Clear Cart',
              icon: const Icon(Icons.delete_sweep),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (dialogContext) {
                    return AlertDialog(
                      title: const Text('Clear Cart?'),
                      content: const Text(
                        'Remove all products from your cart?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(dialogContext);
                          },
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            cart.clearCart();
                            Navigator.pop(dialogContext);
                          },
                          child: const Text('Clear'),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
        ],
      ),

      body: cart.totalItems == 0
          ? _buildEmptyCart(context)
          : Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: cart.cartItems.entries.map((entry) {
                final product = products.firstWhere(
                      (p) => p.id == entry.key,
                );

                final quantity = entry.value;

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 25,
                          child: Icon(product.icon),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '৳${product.price.toStringAsFixed(0)}',
                              ),
                              Text(
                                'Total: ৳${(product.price * quantity).toStringAsFixed(0)}',
                                style: const TextStyle(
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ),

                        IconButton(
                          onPressed: () {
                            cart.decreaseQuantity(product.id);
                          },
                          icon: const Icon(
                            Icons.remove_circle_outline,
                          ),
                        ),

                        Text(
                          '$quantity',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),

                        IconButton(
                          onPressed: () {
                            cart.increaseQuantity(product.id);
                          },
                          icon: const Icon(
                            Icons.add_circle_outline,
                          ),
                        ),

                        IconButton(
                          onPressed: () {
                            cart.removeFromCart(product.id);
                          },
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          _buildCartSummary(context, cart),
        ],
      ),
    );
  }

  // EMPTY CART
  Widget _buildEmptyCart(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.shopping_cart_outlined,
            size: 90,
            color: Colors.grey,
          ),

          const SizedBox(height: 15),

          const Text(
            'Your Cart is Empty!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          const Text('Add some products to your cart.'),

          const SizedBox(height: 20),

          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(Icons.shopping_bag),
            label: const Text('Continue Shopping'),
          ),
        ],
      ),
    );
  }

  // CART SUMMARY
  Widget _buildCartSummary(
      BuildContext context,
      CartProvider cart,
      ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.deepPurple.shade50,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Cart Summary',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          _summaryRow(
            'Total Items',
            '${cart.totalItems}',
          ),

          _summaryRow(
            'Subtotal',
            '৳${cart.subtotal.toStringAsFixed(2)}',
          ),

          _summaryRow(
            'Discount (10%)',
            '- ৳${cart.discount.toStringAsFixed(2)}',
          ),

          const Divider(height: 20),

          _summaryRow(
            'Final Total',
            '৳${cart.finalTotal.toStringAsFixed(2)}',
            bold: true,
          ),

          if (cart.subtotal <= 2000)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Add products to exceed ৳2000 and get 10% discount.',
                style: TextStyle(
                  color: Colors.deepPurple,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _summaryRow(
      String title,
      String value, {
        bool bold = false,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: bold ? 18.0 : 15.0,
              fontWeight:
              bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: bold ? 18.0 : 15.0,
              fontWeight:
              bold ? FontWeight.bold : FontWeight.normal,
              color: bold ? Colors.deepPurple : Colors.black,
            ),
          ),
        ],
      ),
    );
  }}