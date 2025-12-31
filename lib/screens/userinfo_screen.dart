import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:flutter/material.dart';

class UserInfoScreen extends StatefulWidget {
  const UserInfoScreen({super.key});

  @override
  State<UserInfoScreen> createState() => _UserInfoScreenState();
}

class _UserInfoScreenState extends State<UserInfoScreen> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();

  LatLng? _selectedLocation;
  bool _isLoadingLocation = true;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  /// الحصول على الموقع الحالي
  Future<void> _getCurrentLocation() async {
    final location = Location();

    try {
      bool serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();
        if (!serviceEnabled) {
          _showErrorSnackBar('خدمة الموقع غير مفعلة.');
          setState(() => _isLoadingLocation = false);
          return;
        }
      }

      PermissionStatus permissionGranted = await location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) {
          _showErrorSnackBar('الإذن للوصول إلى الموقع غير ممنوح.');
          setState(() => _isLoadingLocation = false);
          return;
        }
      }

      if (permissionGranted == PermissionStatus.deniedForever) {
        _showErrorSnackBar('الإذن مرفوض بشكل دائم. يرجى تمكينه من الإعدادات.');
        setState(() => _isLoadingLocation = false);
        return;
      }

      final currentLocation = await location.getLocation();
      setState(() {
        _selectedLocation =
            LatLng(currentLocation.latitude!, currentLocation.longitude!);
        _isLoadingLocation = false;
      });
    } catch (e) {
      _showErrorSnackBar('حدث خطأ أثناء الحصول على الموقع: $e');
      setState(() => _isLoadingLocation = false);
    }
  }

  /// عرض رسالة خطأ
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  /// تحديث الموقع عند الضغط على الخريطة
  void _selectLocation(LatLng location) {
    setState(() {
      _selectedLocation = location;
    });
  }

  /// تأكيد بيانات المستخدم
  void _confirmUserInfo() {
    if (_firstNameController.text.isEmpty ||
        _lastNameController.text.isEmpty ||
        _selectedLocation == null) {
      _showErrorSnackBar('يرجى إدخال جميع البيانات واختيار الموقع.');
      return;
    }

    Navigator.of(context).pushNamed(
      '/home',
      arguments: {
        'firstName': _firstNameController.text,
        'lastName': _lastNameController.text,
        'location': _selectedLocation,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('معلومات المستخدم')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  controller: _firstNameController,
                  decoration: InputDecoration(
                    labelText: 'الاسم الأول',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _lastNameController,
                  decoration: InputDecoration(
                    labelText: 'الاسم الأخير',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _isLoadingLocation
                ? const Center(child: CircularProgressIndicator())
                : Stack(
                    children: [
                      GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: _selectedLocation ??
                              const LatLng(30.0444, 31.2357), // القاهرة
                          zoom: 12,
                        ),
                        onTap: _selectLocation,
                        markers: _selectedLocation != null
                            ? {
                                Marker(
                                  markerId: const MarkerId('selected-location'),
                                  position: _selectedLocation!,
                                ),
                              }
                            : {},
                      ),
                      Positioned(
                        top: 16,
                        left: 16,
                        right: 16,
                        child: Container(
                          padding: const EdgeInsets.all(8.0),
                          color: Colors.black.withOpacity(0.7),
                          child: const Text(
                            'اضغط على الخريطة لتغيير الموقع الحالي',
                            style: TextStyle(color: Colors.white),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: _confirmUserInfo,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'تأكيد البيانات',
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
