import 'package:flutter/material.dart';

class OrderTrackingScreen extends StatelessWidget {
  final String? orderId;

  const OrderTrackingScreen({super.key, this.orderId});

  @override
  Widget build(BuildContext context) {
    // الحصول على المعرف من arguments أو من الـ orderId الممرر
    final String? passedOrderId =
        ModalRoute.of(context)?.settings.arguments as String?;
    final String? displayedOrderId = orderId ?? passedOrderId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تتبع الطلبات'),
      ),
      body: Center(
        child: (displayedOrderId == null || displayedOrderId.isEmpty)
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.hourglass_empty,
                    size: 100,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'لا توجد طلبات حتى الآن.',
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.local_shipping,
                    size: 100,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'تتبع الطلب: $displayedOrderId',
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  // إضافة تفاصيل حالة الطلب مثل "قيد التحضير" أو "في الطريق"
                  const Text(
                    'حالة الطلب: قيد التحضير', // يمكن أن يكون هنا حالة حقيقية للطلب
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      // هنا يمكن إضافة وظيفة الإلغاء أو عرض التفاصيل
                    },
                    child: const Text('عرض التفاصيل'),
                  ),
                ],
              ),
      ),
    );
  }
}
