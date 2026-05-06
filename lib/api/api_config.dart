// const String kApiBaseUrl =
// const String kApiBaseUrl = 'https://factorybridge-backend-production-5b48.up.railway.app/api';

const String kApiBaseUrl = 'https://factorybridge-backend-production-5b48.up.railway.app/api';

Uri apiUri(String path) {
  return Uri.parse('$kApiBaseUrl/$path');
}
