/// Update this value once for all backend requests.
///
/// For local development:
/// - Flutter web / Edge: use 'localhost'
/// - Android emulator: use '10.0.2.2'
/// - iOS simulator, macOS, Windows, Linux: use 'localhost'
/// - Physical device: use your machine LAN IP (e.g. 192.168.x.x)
const String kApiBaseUrl =
    'https://factorybridge-backend-production.up.railway.app/api';

Uri apiUri(String path) {
  return Uri.parse('$kApiBaseUrl/$path');
}
