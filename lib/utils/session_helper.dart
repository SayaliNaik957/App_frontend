import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SessionHelper {
  static final _storage = FlutterSecureStorage();
  static const _key = "touristId";

  static Future saveTouristId(String id) async {
    await _storage.write(key: _key, value: id);
  }

  static Future<String?> getTouristId() async {
    return await _storage.read(key: _key);
  }


  static Future logout() async {
    await _storage.delete(key: _key);
  }
}
