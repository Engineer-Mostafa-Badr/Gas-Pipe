import 'package:flutter_map/flutter_map.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

class OpenStreetMapScreen extends StatelessWidget {
  const OpenStreetMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // الموقع الافتراضي (القاهرة)
    // ignore: prefer_const_constructors
    final LatLng initialLocation = LatLng(30.0444, 31.2357);

    return Scaffold(
      appBar: AppBar(
        title: const Text('OpenStreetMap'),
        centerTitle: true,
      ),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: initialLocation, // مركز الخريطة
          initialZoom: 13.0, // مستوى التكبير
        ),
        children: [
          // طبقة الخريطة
          TileLayer(
            urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
            subdomains: const ['a', 'b', 'c'], // نطاقات OpenStreetMap
          ),
          // طبقة العلامات
          MarkerLayer(
            markers: [
              Marker(
                point: initialLocation,
                width: 50,
                height: 50,
                child: const Icon(
                  Icons.location_pin,
                  color: Colors.red,
                  size: 40,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
