import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

class MapScreen extends StatefulWidget {
  final double latitude;
  final double longitude;
  final String placeName;

  final double? currentLatitude;
  final double? currentLongitude;

  const MapScreen({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.placeName,
    this.currentLatitude,
    this.currentLongitude,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController mapController = MapController();

  void goToMyLocation() {
    if (widget.currentLatitude == null || widget.currentLongitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Current location is unavailable'),
        ),
      );
      return;
    }

    mapController.move(
      LatLng(
        widget.currentLatitude!,
        widget.currentLongitude!,
      ),
      16.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Marker> markers = [
      Marker(
        point: LatLng(widget.latitude, widget.longitude),
        width: 120,
        height: 120,
        child: const Icon(
          Icons.location_pin,
          color: Colors.red,
          size: 40,
        ),
      ),
    ];

    if (widget.currentLatitude != null && widget.currentLongitude != null) {
      markers.add(
        Marker(
          point: LatLng(
            widget.currentLatitude!,
            widget.currentLongitude!,
          ),
          width: 120,
          height: 120,
          child: const Icon(
            Icons.person_pin_circle_rounded,
            color: Color.fromARGB(254, 3, 108, 140),
            size: 35,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.placeName),
      ),
      body: FlutterMap(
        mapController: mapController,
        options: MapOptions(
          initialCenter: LatLng(
            widget.latitude,
            widget.longitude,
          ),
          initialZoom: 15.0,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.client',
          ),
          RichAttributionWidget(
            alignment: AttributionAlignment.bottomLeft,
            attributions: [
              TextSourceAttribution(
                'OpenStreetMap contributors',
                onTap: () async {
                  final url = Uri.parse(
                    'https://www.openstreetmap.org/copyright',
                  );
                  await launchUrl(url);
                },
              ),
            ],
          ),
          MarkerLayer(markers: markers),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: goToMyLocation,
        tooltip: 'Where Am I?',
        child: const Icon(Icons.my_location),
      ),
    );
  }
}
