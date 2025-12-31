import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';

class PermissionScreen extends StatefulWidget {
  const PermissionScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _PermissionScreenState createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> {
  PermissionStatus locationStatus = PermissionStatus.denied;

  @override
  void initState() {
    super.initState();
    checkPermissions();
  }

  /// Check the current status of location permissions.
  Future<void> checkPermissions() async {
    final status = await Permission.location.status;
    setState(() {
      locationStatus = status;
    });
  }

  /// Request location permissions from the user.
  Future<void> requestPermissions() async {
    final newStatus = await Permission.location.request();
    setState(() {
      locationStatus = newStatus;
    });

    // Handle the result of the request
    if (newStatus.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("إذن الموقع تم منحه!")),
      );
    } else if (newStatus.isDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("لم يتم منح إذن الموقع.")),
      );
    } else if (newStatus.isPermanentlyDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text("الإذن تم رفضه بشكل دائم. الرجاء تمكينه من إعدادات الهاتف."),
        ),
      );
    }
  }

  /// Open the app settings screen.
  void openSettings() {
    openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("طلب الأذونات")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              'الرجاء منح إذن الوصول إلى الموقع للاستمرار.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            Icon(
              locationStatus == PermissionStatus.granted
                  ? Icons.check_circle
                  : Icons.warning,
              size: 50,
              color: locationStatus == PermissionStatus.granted
                  ? Colors.green
                  : Colors.red,
            ),
            const SizedBox(height: 20),
            Text(
              locationStatus == PermissionStatus.granted
                  ? "تم منح الإذن"
                  : "الإذن غير ممنوح",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: locationStatus == PermissionStatus.granted
                    ? Colors.green
                    : Colors.red,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: requestPermissions,
              child: const Text('طلب الإذن'),
            ),
            if (locationStatus.isDenied || locationStatus.isPermanentlyDenied)
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: ElevatedButton(
                  onPressed: openSettings,
                  child: const Text('فتح الإعدادات'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
