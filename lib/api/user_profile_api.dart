import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import '../profile_data_store.dart';
import 'dart:typed_data';

class UserProfileApi {
  static Map<String, String> _jsonHeaders(String token) {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<UserProfileData?> fetchProfile(
    String userType,
    String token,
  ) async {
    final url = apiUri('$userType/profile');
    final response = await http.get(url, headers: _jsonHeaders(token));

    if (response.statusCode == 404) return null;

    if (response.statusCode != 200) {
      throw Exception('Failed to load profile: ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final profileData = body['data'] as Map<String, dynamic>;
    return UserProfileData.fromJson({...profileData, 'userType': userType});
  }

  static Future<http.StreamedResponse> _sendMultipart({
    required String method,
    required Uri url,
    required String token,
    required Map<String, String> fields,
    File? imageFile,
    Uint8List? imageBytes,
    String? imageFileName,
    String fileFieldName = 'logo',
  }) async {
    final request = http.MultipartRequest(method, url)
      ..headers['Authorization'] = 'Bearer $token'
      ..fields.addAll(fields);

    if (imageBytes != null) {
      request.files.add(http.MultipartFile.fromBytes(
        fileFieldName,
        imageBytes,
        filename: imageFileName ?? 'logo.png',
      ));
    } else if (imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath(
        fileFieldName,
        imageFile.path,
      ));
    }

    return request.send();
  }

  static Future<http.StreamedResponse> _sendMultipartWithMedia({
    required String method,
    required Uri url,
    required String token,
    required Map<String, String> fields,
    List<File>? mediaFiles,
    List<Uint8List>? mediaBytes,
    List<String>? mediaFileNames,
    List<String>? existingMediaUrls,
    List<Uint8List?>? productImageBytes,
  }) async {
    final request = http.MultipartRequest(method, url)
      ..headers['Authorization'] = 'Bearer $token'
      ..fields.addAll(fields);

    if (existingMediaUrls != null && existingMediaUrls.isNotEmpty) {
      request.fields['existingMediaUrls'] = jsonEncode(existingMediaUrls);
    }

    if (mediaFiles != null) {
      for (final file in mediaFiles) {
        request.files.add(
          await http.MultipartFile.fromPath('media', file.path),
        );
      }
    }

    if (productImageBytes != null) {
      for (int i = 0; i < productImageBytes.length; i++) {
        final bytes = productImageBytes[i];
        if (bytes != null) {
          request.files.add(
            http.MultipartFile.fromBytes(
              'productImage_$i',
              bytes,
              filename: 'product_$i.jpg',
            ),
          );
        }
      }
    }

    if (mediaBytes != null) {
      for (int i = 0; i < mediaBytes.length; i++) {
        final fileName = (mediaFileNames != null && i < mediaFileNames.length)
            ? mediaFileNames[i]
            : 'media_$i.jpg';
        request.files.add(
          http.MultipartFile.fromBytes('media', mediaBytes[i],
              filename: fileName),
        );
      }
    }

    return request.send();
  }

  static Map<String, String> _brandFields(UserProfileData profile) {
    return {
      'brandName': profile.businessName ?? '',
      'description': profile.description ?? '',
      'location': profile.location ?? '',
      'productCategories': profile.productCategories ?? '',
      'industry': profile.industry ?? '',
      'contactInformation': profile.contactInfo ?? '',
    };
  }

  static Map<String, String> _factoryFields(UserProfileData profile) {
    final fields = <String, String>{
      'factoryName': profile.businessName ?? '',
      'description': profile.description ?? '',
      'location': profile.location ?? '',
      'productCategories': profile.productCategories ?? '',
      'productionCapacity': profile.productionCapacity ?? '',
      'certifications': profile.certifications ?? '',
      'machinery': profile.machinery ?? '',
    };

    if (profile.factoryProducts.isNotEmpty) {
      fields['factoryProducts'] = jsonEncode(
        profile.factoryProducts.map((p) => p.toJson()).toList(),
      );
    }

    return fields;
  }

  static UserProfileData _parseResponse(
    http.Response response,
    UserProfileData original,
  ) {
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>?;
    if (data != null) {
      List<String> mediaUrls = [];
      if (data['media'] is List) {
        mediaUrls = (data['media'] as List).map((e) => e.toString()).toList();
      }

      return UserProfileData.fromJson({
        ...data,
        'userType': original.userType,
        'email': original.email,
        'username': original.username,
        'profileImageUrl':
            data['logo']?.toString().isNotEmpty == true
                ? data['logo']
                : mediaUrls.isNotEmpty
                    ? mediaUrls.first
                    : original.profileImageUrl,
      });
    }
    return original;
  }

  static Future<UserProfileData> createProfile(
    UserProfileData profile,
    String token, {
    File? logoFile,
    Uint8List? logoBytes,
    String? logoFileName,
    List<File>? mediaFiles,
    List<Uint8List>? mediaBytes,
    List<String>? mediaFileNames,
    List<Uint8List?>? productImageBytes,
  }) async {
    final url = apiUri('${profile.userType}/profile');
    http.StreamedResponse streamed;

    if (profile.userType == 'factory') {  // ← شيلنا الشرط الزيادة
      streamed = await _sendMultipartWithMedia(
        method: 'POST',
        url: url,
        token: token,
        fields: _factoryFields(profile),
        mediaFiles: mediaFiles,
        mediaBytes: mediaBytes,
        mediaFileNames: mediaFileNames,
        productImageBytes: productImageBytes,
      );
    } else {
      streamed = await _sendMultipart(
        method: 'POST',
        url: url,
        token: token,
        fields: _brandFields(profile),
        imageFile: logoFile,
        imageBytes: logoBytes,
        imageFileName: logoFileName,
      );
    }

    final response = await http.Response.fromStream(streamed);
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create profile: ${response.statusCode}');
    }
    return _parseResponse(response, profile);
  }

  static Future<UserProfileData> updateProfile(
    UserProfileData profile,
    String token, {
    File? logoFile,
    Uint8List? logoBytes,
    String? logoFileName,
    List<File>? mediaFiles,
    List<Uint8List>? mediaBytes,
    List<String>? mediaFileNames,
    List<String>? existingMediaUrls,
    List<Uint8List?>? productImageBytes,
  }) async {
    final url = apiUri('${profile.userType}/profile');
    http.StreamedResponse streamed;

    if (profile.userType == 'factory') {
      streamed = await _sendMultipartWithMedia(
        method: 'PUT',
        url: url,
        token: token,
        fields: _factoryFields(profile),
        mediaFiles: mediaFiles,
        mediaBytes: mediaBytes,
        mediaFileNames: mediaFileNames,
        existingMediaUrls: (mediaFiles != null && mediaFiles.isNotEmpty) ||
                (mediaBytes != null && mediaBytes.isNotEmpty)
            ? []
            : existingMediaUrls ?? profile.mediaUrls,
        productImageBytes: productImageBytes,
      );
    } else {
      streamed = await _sendMultipart(
        method: 'PUT',
        url: url,
        token: token,
        fields: _brandFields(profile),
        imageFile: logoFile,
        imageBytes: logoBytes,
        imageFileName: logoFileName,
      );
    }

    final response = await http.Response.fromStream(streamed);
    if (response.statusCode != 200) {
      throw Exception('Failed to update profile: ${response.statusCode}');
    }
    return _parseResponse(response, profile);
  }

  static Future<UserProfileData> saveOrUpdateProfile(
    UserProfileData profile,
    String token, {
    File? logoFile,
    Uint8List? logoBytes,
    String? logoFileName,
    List<File>? mediaFiles,
    List<Uint8List>? mediaBytes,
    List<String>? mediaFileNames,
    List<String>? existingMediaUrls,
    List<Uint8List?>? productImageBytes,
  }) async {
    final existing = await fetchProfile(profile.userType, token);
    if (existing == null) {
      return createProfile(
        profile,
        token,
        logoFile: logoFile,
        logoBytes: logoBytes,
        logoFileName: logoFileName,
        mediaFiles: mediaFiles,
        mediaBytes: mediaBytes,
        mediaFileNames: mediaFileNames,
        productImageBytes: productImageBytes,
      );
    }
    return updateProfile(
      profile,
      token,
      logoFile: logoFile,
      logoBytes: logoBytes,
      logoFileName: logoFileName,
      mediaFiles: mediaFiles,
      mediaBytes: mediaBytes,
      mediaFileNames: mediaFileNames,
      existingMediaUrls: existingMediaUrls ?? profile.mediaUrls,
      productImageBytes: productImageBytes,
    );
  }
}