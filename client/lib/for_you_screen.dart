import 'package:flutter/material.dart';
import 'api_services.dart';
import 'device_id.dart';
import 'screens/loading_screen.dart';
import 'screens/place_details.dart';
import 'screens/theme.dart';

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

  static const Color backgroundColor = Color(0xFFF6F2E6);
  static const Color accentColor = Color(0xFF24766F);
  static const Color badgeColor = Color(0xFFE7F1EF);

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
  }

  Future<void> _loadRecommendations() async {
    debugPrint('FYP CURRENT LAT: ${widget.lat}');
    debugPrint('FYP CURRENT LNG: ${widget.lng}');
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

      debugPrint('ForYou [$deviceId] res=$res');

      final raw = (res['recommendations'] ??
          res['items'] ??
          res['places'] ??
          const <dynamic>[]) as List<dynamic>;

      if (!mounted) return;

      setState(() {
        _items = raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('There was an error. Please try again. '),
          backgroundColor: AppColors.primaryTeal,
        ),
      );

      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  String _formatDistance(Map<String, dynamic> place) {
    final distanceKm = double.tryParse(
      (place['distance_km'] ?? '').toString(),
    );

    if (distanceKm == null) return '';

    if (distanceKm < 1) {
      return '${(distanceKm * 1000).round()} m';
    }

    return '${distanceKm.toStringAsFixed(2)} km';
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

  void _openPlace(Map<String, dynamic> place) {
    if (widget.onOpenPlace != null) {
      widget.onOpenPlace!(place);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PlaceDetails(
            place: place,
          ),
        ),
      );
    }
  }

  Widget _buildPlaceCard(Map<String, dynamic> place) {
    final name = (place['name'] ?? 'Place').toString();
    final distance = _formatDistance(place);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _openPlace(place),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 22,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF292F35),
                    ),
                  ),
                ),
                if (distance.isNotEmpty) ...[
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      distance,
                      style: const TextStyle(
                        color: accentColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        title: const Text(
          'For You',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _loadRecommendations,
            icon: const Icon(
              Icons.refresh,
              color: accentColor,
            ),
            tooltip: 'Reload recommendations',
          ),
          IconButton(
            onPressed: _resetEvents,
            icon: const Icon(
              Icons.delete_outline,
              color: accentColor,
            ),
            tooltip: 'Reset history',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CustomLoadingPin())
          : _error != null
              ? Center(
                  child: Text(
                    _error!,
                    textAlign: TextAlign.center,
                  ),
                )
              : RefreshIndicator(
                  color: accentColor,
                  onRefresh: _loadRecommendations,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      28,
                      12,
                      28,
                      24,
                    ),
                    children: [
                      Text(
                        '${_items.length} places recommended for you',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF777777),
                        ),
                      ),
                      const SizedBox(height: 32),
                      if (_items.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 100),
                          child: Center(
                            child: Text(
                              'No recommendations yet.',
                            ),
                          ),
                        )
                      else
                        ..._items.map(_buildPlaceCard),
                    ],
                  ),
                ),
    );
  }
}
