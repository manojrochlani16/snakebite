/// Connectivity helper stub.
/// Replaced later by connectivity_plus once native plugin builds are verified.
class NetworkUtils {
  static Future<bool> isOnline() async => true;

  static Stream<bool> get connectivityStream => const Stream<bool>.empty();
}
