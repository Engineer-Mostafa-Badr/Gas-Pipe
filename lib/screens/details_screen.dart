import 'package:flutter/material.dart';

class DetailsScreen extends StatefulWidget {
  final String category;
  final List<String> images;
  final Function(Map<String, dynamic>) onAddToCart;

  const DetailsScreen({
    super.key,
    required this.category,
    required this.images,
    required this.onAddToCart,
  });

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  late PageController _pageController;
  bool isAddedToCart = false;
  bool isLoading = false;

  final List<Map<String, String>> reviews = [
    {
      'name': 'عماد',
      'location': 'القاهرة',
      'review': 'منتج رائع! الجودة ممتازة وأوصي به بشدة.'
    },
    {
      'name': 'هند',
      'location': 'الإسكندرية',
      'review': 'التوصيل كان سريعًا. سأطلب مجددًا.'
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _autoSlideImages();
    });
  }

  void _autoSlideImages() async {
    try {
      while (mounted) {
        await Future.delayed(const Duration(seconds: 3));
        if (_pageController.hasClients) {
          int nextPage = (_pageController.page?.toInt() ?? 0) + 1;
          if (nextPage >= widget.images.length) {
            nextPage = 0;
          }
          _pageController.animateToPage(
            nextPage,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        }
      }
    } catch (e) {
      _showError('حدث خطأ أثناء التمرير التلقائي للصور');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String getDescription() {
    switch (widget.category) {
      case 'أسطوانة غاز':
        return 'أسطوانة غاز آمنة عالية الجودة للاستخدام المنزلي.';
      case 'منظم غاز':
        return 'منظم غاز لضمان تدفق آمن ومستقر.';
      case 'خرطوم غاز':
        return 'خرطوم غاز مقاوم للضغط العالي.';
      case 'مياه معدنية':
        return 'مياه معدنية نقية غنية بالمعادن المفيدة.';
      default:
        return 'منتج عالي الجودة مضمون.';
    }
  }

  String getUsageInstructions() {
    switch (widget.category) {
      case 'أسطوانة غاز':
        return 'تُستخدم لتزويد المواقد بالغاز بأمان.';
      case 'منظم غاز':
        return 'يُثبت على الأسطوانة لتنظيم تدفق الغاز.';
      case 'خرطوم غاز':
        return 'يُستخدم لتوصيل الأسطوانة بالجهاز.';
      case 'مياه معدنية':
        return 'مياه نقية مناسبة للشرب والاستخدام اليومي.';
      default:
        return 'استخدم وفقًا للتعليمات المرفقة.';
    }
  }

  String getPrice() {
    switch (widget.category) {
      case 'أسطوانة غاز':
        return '350 ج.م';
      case 'منظم غاز':
        return '150 ج.م';
      case 'خرطوم غاز':
        return '100 ج.م';
      case 'مياه معدنية':
        return '20 ج.م';
      default:
        return 'غير متوفر';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: 250,
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _pageController,
                    itemCount: widget.images.length,
                    itemBuilder: (context, index) {
                      try {
                        return Image.asset(
                          widget.images[index],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Image.asset(
                                'assets/images/default_image.jpg',
                                fit: BoxFit.cover);
                          },
                        );
                      } catch (e) {
                        _showError('خطأ في تحميل الصورة');
                        return Container(
                          color: Colors.grey,
                          child: const Center(
                            child: Text(
                              'خطأ في تحميل الصورة',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'وصف المنتج: ',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    getDescription(),
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'السعر: ${getPrice()}',
                    style: const TextStyle(fontSize: 16, color: Colors.green),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      try {
                        setState(() => isLoading = true);
                        await Future.delayed(const Duration(seconds: 1));
                        widget.onAddToCart({
                          'name': widget.category,
                          'image': widget.images.first,
                        });
                        setState(() {
                          isLoading = false;
                          isAddedToCart = true;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('تم إضافة المنتج إلى العربة!'),
                          ),
                        );
                      } catch (e) {
                        _showError('فشل إضافة المنتج إلى العربة');
                      }
                    },
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('إضافة إلى العربة'),
            ),
          ],
        ),
      ),
    );
  }
}
