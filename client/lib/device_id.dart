import 'package:shared_preferences/shared_preferences.dart';

class DeviceIdService {
  static const _key = 'geoguide_device_id';
  static String? _cachedId;

  static Future<String> getOrCreate() async {
    if (_cachedId != null) return _cachedId!;
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(_key);
    if (id == null || id.isEmpty) {
      id = 'dev_${DateTime.now().millisecondsSinceEpoch}_${prefs.hashCode}';
      await prefs.setString(_key, id);
    }
    _cachedId = id;
    return id;
  }
}
