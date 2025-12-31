import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'details_screen.dart';
import 'cart_screen.dart';

class HomeScreen extends StatelessWidget {
  final Function(bool) onThemeToggle;
  final String firstName;

  HomeScreen({
    super.key,
    required this.onThemeToggle,
    required this.firstName,
    required void Function(String langCode) onLanguageChange,
  });

  final List<Map<String, dynamic>> categories = [
    {
      'name': 'تعبئة أسطوانة غاز',
      'mainImage':
          'assets/images/images_home_screen/filled_gas_cylinder.jpg.jpg',
      'images': [
        'assets/images/product1/image_1.webp',
        'assets/images/product1/image_2 (2).jpg',
        'assets/images/product1/image_3 (2).jpg',
        'assets/images/product1/image_4.jpg',
        'assets/images/product1/image_5 (2).jpg',
        'assets/images/product1/image_6 (2).webp',
      ],
      'details': 'تعبئة أسطوانة غاز بأعلى جودة وآمان.',
    },
    {
      'name': 'شراء أسطوانة غاز مملوءة',
      'mainImage': 'assets/images/images_home_screen/gas_refill.webp',
      'images': [
        'assets/images/product2/image_1.jpg',
        'assets/images/product2/image_2.jpg',
        'assets/images/product2/image_3.jpg',
        'assets/images/product2/image_4.webp',
        'assets/images/product2/image_5.jpg',
        'assets/images/product2/image_6.webp',
      ],
      'details': 'أسطوانة غاز مملوءة وجاهزة للاستخدام.',
    },
    {
      'name': 'شراء منظم غاز',
      'mainImage': 'assets/images/images_home_screen/gas_regulator.jpg.jpg',
      'images': [
        'assets/images/product3/image_1 (2).jpg',
        'assets/images/product3/image_2 (3).jpg',
        'assets/images/product3/image_3 (3).jpg',
        'assets/images/product3/image_4 (2).webp',
        'assets/images/product3/image_5.webp',
        'assets/images/product3/image_6.jpg',
      ],
      'details': 'منظم غاز آمن وسهل الاستخدام.',
    },
    {
      'name': 'شراء خرطوم غاز',
      'mainImage': 'assets/images/images_home_screen/gas_hose.jpg.webp',
      'images': [
        'assets/images/product4/image_1 (4).jpg',
        'assets/images/product4/image_2.webp',
        'assets/images/product4/image_3.png',
        'assets/images/product4/image_4 (2).jpg',
        'assets/images/product4/image_5 (3).webp',
        'assets/images/product4/image_6 (2).jpg',
      ],
      'details': 'خرطوم غاز مقاوم للضغط العالي.',
    },
    {
      'name': 'شراء مياه معدنية 10 لتر',
      'mainImage': 'assets/images/images_home_screen/mineral_water_10l.jpg.png',
      'images': [
        'assets/images/product5/image_1 (3).jpg',
        'assets/images/product5/image_2 (4).jpg',
        'assets/images/product5/image_3 (4).jpg',
        'assets/images/product5/image_4 (3).webp',
        'assets/images/product5/image_5 (2).webp',
        'assets/images/product5/image_6.png',
      ],
      'details': 'مياه معدنية نقية بسعة 10 لتر.',
    },
  ];

  Future<bool> checkInternetConnection(BuildContext context) async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.none) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا يوجد اتصال بالإنترنت!'),
        ),
      );
      return false;
    }
    return true;
  }

  void _addToCart(Map<String, dynamic> product, BuildContext context) {
    final List<Map<String, dynamic>> cartItems = [];
    cartItems.add(product);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CartScreen(cartItems: cartItems),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Car Gas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => Navigator.pushNamed(context, '/cart'),
          ),
        ],
      ),
      body: categories.isEmpty
          ? const Center(
              child: Text(
                'لا توجد منتجات متاحة حالياً.',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return GestureDetector(
                  onTap: () async {
                    bool hasInternet = await checkInternetConnection(context);
                    if (hasInternet) {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) =>
                            const Center(child: CircularProgressIndicator()),
                      );
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailsScreen(
                            category: category['name'],
                            images: List<String>.from(category['images']),
                            onAddToCart: (product) =>
                                _addToCart(product, context),
                          ),
                        ),
                      ).then((_) {
                        Navigator.of(context).pop();
                      });
                    }
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    height: screenHeight * 0.4,
                    width: screenWidth,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.5),
                          spreadRadius: 2,
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.asset(
                              category['images'][0] ??
                                  'assets/images/images_home_screen/default_image.jpg',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 16,
                          left: 16,
                          right: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 8.0, horizontal: 16.0),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              category['name'],
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
