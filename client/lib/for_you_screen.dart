import 'package:flutter/material.dart';
import 'api_services.dart';
import 'device_id.dart';

class ForYouScreen extends StatefulWidget {
  final double lat;
  final double lng;
  final void Function(Map<String, dynamic> place)? onOpenPlace;

  const ForYouScreen({
    super.key,
    required this.lat,
    required this.lng,
    this.onOpenPlace,
  });

  @override
  State<ForYouScreen> createState() => _ForYouScreenState();
}

class _ForYouScreenState extends State<ForYouScreen> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
  }

  Future<void> _loadRecommendations() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final deviceId = await DeviceIdService.getOrCreate();
      final res = await ApiService.getForYouRecommendations(
        deviceId: deviceId,
        lat: widget.lat,
        lng: widget.lng,
      );
      final raw =
          (res['recommendations'] ?? res['places'] ?? []) as List<dynamic>;
      setState(() {
        _items = raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _resetEvents() async {
    try {
      final deviceId = await DeviceIdService.getOrCreate();
      await ApiService.resetForYouEvents(deviceId);
      await _loadRecommendations();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Reset failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('For You'),
        actions: [
          IconButton(
            onPressed: _resetEvents,
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset history',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _items.isEmpty
                  ? const Center(child: Text('No recommendations yet.'))
                  : ListView.builder(
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        final place = _items[index];
                        final name = (place['name'] ?? 'Place').toString();
                        final category = (place['category'] ?? '').toString();
                        return ListTile(
                          title: Text(name),
                          subtitle: Text(category),
                          onTap: () => widget.onOpenPlace?.call(place),
                        );
                      },
                    ),
    );
  }
}
