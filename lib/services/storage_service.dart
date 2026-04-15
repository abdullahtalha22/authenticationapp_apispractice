import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _tokenKey = "token";

  ///  Save Token
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  ///  Get Token
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  ///  Delete Token
  static Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }

  ///  Clear All
  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}