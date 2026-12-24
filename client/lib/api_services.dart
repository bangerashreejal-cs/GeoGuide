import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'cached_places.dart';

class ApiService {
  static const String baseUrl = 'https://geoguide-bmgl.onrender.com';

  static Future<List<dynamic>> getPlacesByCategory(String category) async {
    final url = Uri.parse(
      '$baseUrl/places?category=${Uri.encodeComponent(category)}',
    );
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 45));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      throw Exception('Server error: ${response.statusCode}');
    } on TimeoutException {
      throw Exception('Server is waking up from sleep. Please try again.');
    } catch (e) {
      throw Exception('No internet connection or network failure.');
    }
  }

  static Future<List<dynamic>> getNearbyPlaces({
    required double lat,
    required double lng,
    int maxDistance = 1000,
    int limit = 1,
    String? category,
  }) async {
    var urlString =
        '$baseUrl/places/nearby?lat=$lat&lng=$lng&maxDistance=$maxDistance&limit=$limit';
    if (category != null && category.isNotEmpty) {
      urlString += '&category=${Uri.encodeComponent(category)}';
    }
    try {
      final response = await http.get(Uri.parse(urlString)).timeout(
            const Duration(seconds: 45),
          );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (category != null && category.isNotEmpty) {
          final mapList =
              data.map((e) => Map<String, dynamic>.from(e)).toList();
          await PlaceCacheService.saveNearbyPlaces(mapList, category: category);
        }
        return data;
      }
      throw Exception('Backend returned status code ${response.statusCode}');
    } on TimeoutException {
      throw Exception('Backend request timed out.');
    } catch (e) {
      throw Exception('Backend request failed: $e');
    }
  }

  static Future<void> logNavigateEvent({
    required String deviceId,
    required String placeId,
    required String category,
  }) async {
    final url = Uri.parse('$baseUrl/api/events/navigate');
    try {
      await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'device_id': deviceId,
              'place_id': placeId,
              'category': category,
            }),
          )
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint('Navigate event log failed: $e');
    }
  }

  static Future<Map<String, dynamic>> getForYouRecommendations({
    required String deviceId,
    required double lat,
    required double lng,
    int maxDistance = 20000,
    int limit = 10,
  }) async {
    final url = Uri.parse(
      '$baseUrl/api/recommendations/for-you'
      '?device_id=${Uri.encodeComponent(deviceId)}'
      '&lat=$lat&lng=$lng&maxDistance=$maxDistance&limit=$limit',
    );
    final response = await http.get(url).timeout(const Duration(seconds: 45));
    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(response.body));
    }
    throw Exception('For You failed: ${response.statusCode}');
  }

  static Future<void> resetForYouEvents(String deviceId) async {
    final url = Uri.parse(
      '$baseUrl/api/events/reset?device_id=${Uri.encodeComponent(deviceId)}',
    );
    final response =
        await http.delete(url).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Reset failed: ${response.statusCode}');
    }
  }
}
