/// Local key-value storage stub.
/// Replaced later by flutter_secure_storage once native plugin builds are verified.
class SecureStorage {
  static final Map<String, String> _store = {};

  static Future<void> write(String key, String value) async {
    _store[key] = value;
  }

  static Future<String?> read(String key) async => _store[key];

  static Future<void> delete(String key) async {
    _store.remove(key);
  }

  static Future<void> deleteAll() async {
    _store.clear();
  }
}
