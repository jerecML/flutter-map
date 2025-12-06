import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geo_bg_service/services/location.dart';
import 'package:latlong2/latlong.dart';

class Map extends StatefulWidget {
  const Map({super.key});

  @override
  State<Map> createState() => _MapState();
}

class _MapState extends State<Map> {
  LatLng? deviceLocation;
  Stream<LatLng>? _locationStream;

  double mapInitialZoom = 18;
  final mapController = MapController();

  bool isMapReady = false;

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  Future<void> _initLocation() async {
    final location = await getDeviceLocation();
    if (location != null) {
      setState(() => deviceLocation = location);
    } else {
      // Optionally show dialog asking to enable location
      return;
    }

    _locationStream = getDeviceLocationStream();

    _locationStream!.listen((latLng) {
      setState(() {
        deviceLocation = latLng;
      });

      if (isMapReady) {
        mapController.move(latLng, 18);
      }

      print('getDeviceLocationStream: $latLng');
    });
  }

  @override
  Widget build(BuildContext context) {
    if (deviceLocation == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: FlutterMap(
        mapController: mapController,
        options: MapOptions(
          onMapReady: () {
            setState(() {
              isMapReady = true;
            });
          },
          initialCenter: deviceLocation!,
          initialZoom: mapInitialZoom,
        ),
        children: [
          TileLayer(
            urlTemplate:
                "https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png",
            subdomains: const ['a', 'b', 'c', 'd'],
            userAgentPackageName: "com.example.geo-bg-service",
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: deviceLocation!,
                width: 40,
                height: 40,
                child: Icon(Icons.location_pin, color: Colors.red, size: 40),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
