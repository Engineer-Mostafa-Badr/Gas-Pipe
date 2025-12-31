import 'package:flutter/material.dart';

class CartScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;

  const CartScreen({required this.cartItems, super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List<Map<String, dynamic>> confirmedOrders = [];

  double get totalPrice {
    return widget.cartItems.isEmpty
        ? 0
        : widget.cartItems.fold(0, (sum, item) {
            return sum + (item['price'] * item['quantity']);
          });
  }

  void removeItem(int index) {
    setState(() {
      widget.cartItems.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم إزالة المنتج من العربة'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void updateQuantity(int index, int quantity) {
    if (quantity < 1) return;
    setState(() {
      widget.cartItems[index]['quantity'] = quantity;
    });
  }

  void confirmOrder() {
    if (widget.cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا يوجد منتجات لتأكيد الطلب')),
      );
      return;
    }
    setState(() {
      confirmedOrders.addAll(widget.cartItems);
      widget.cartItems.clear();
    });
    Navigator.of(context).pop(confirmedOrders);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم تأكيد الطلب بنجاح')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('سلة التسوق'),
      ),
      body: widget.cartItems.isEmpty
          ? const Center(
              child: Text(
                'سلتك فارغة',
                style: TextStyle(fontSize: 18),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: widget.cartItems.length,
                    itemBuilder: (context, index) {
                      final item = widget.cartItems[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            vertical: 8.0, horizontal: 16.0),
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(10),
                          leading: Image.asset(
                            item['image'] ?? 'assets/placeholder.png',
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          ),
                          title: Text(item['name'] ?? 'منتج غير معروف'),
                          subtitle: Row(
                            children: [
                              const Text('الكمية: '),
                              IconButton(
                                icon: const Icon(Icons.remove),
                                onPressed: () {
                                  updateQuantity(index, item['quantity'] - 1);
                                },
                              ),
                              Text('${item['quantity']}'),
                              IconButton(
                                icon: const Icon(Icons.add),
                                onPressed: () {
                                  updateQuantity(index, item['quantity'] + 1);
                                },
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('${item['price'] * item['quantity']} EGP'),
                              IconButton(
                                icon:
                                    const Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  removeItem(index);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'الإجمالي: $totalPrice EGP',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      ElevatedButton(
                        onPressed: confirmOrder,
                        child: const Text('تأكيد الطلب'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
