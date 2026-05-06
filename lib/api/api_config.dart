// const String kApiBaseUrl =
//     'https://factorybridge-backend-production.up.railway.app/api';

const String kApiBaseUrl = 'http://192.168.1.14:3000/api';

Uri apiUri(String path) {
  return Uri.parse('$kApiBaseUrl/$path');
}
