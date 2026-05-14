import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import '../profile_data_store.dart';

class UserProfileApi {
  static Map<String, String> _headers(String token) {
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
    final response = await http.get(url, headers: _headers(token));

    if (response.statusCode == 404) {
      return null;
    }

    if (response.statusCode != 200) {
      throw Exception('Failed to load profile: ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final profileData = body['data'] as Map<String, dynamic>;
    final profile = UserProfileData.fromJson({
      ...profileData,
      'userType': userType,
    });
    return profile;
  }

  static Map<String, dynamic> _profileRequestBody(UserProfileData profile) {
    if (profile.userType == 'brand') {
      return {
        'brandName': profile.businessName,
        'description': profile.description,
        'location': profile.location,
        'productCategories': profile.productCategories,
        'industry': profile.industry,
        'contactInformation': profile.contactInfo,
        'logo': profile.profileImageUrl,
      };
    }

    return {
      'factoryName': profile.businessName,
      'description': profile.description,
      'location': profile.location,
      'productCategories': profile.productCategories,
      'productionCapacity': profile.productionCapacity,
      'certifications': profile.certifications,
      'machinery': profile.machinery,
      'factoryProducts': profile.factoryProducts
          .map((entry) => entry.toJson())
          .toList(),
      'media': [],
    };
  }

  static Future<UserProfileData> createProfile(
    UserProfileData profile,
    String token,
  ) async {
    final url = apiUri('${profile.userType}/profile');
    final response = await http.post(
      url,
      headers: _headers(token),
      body: jsonEncode(_profileRequestBody(profile)),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create profile: ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>?;
    if (data != null) {
      return UserProfileData.fromJson({
        ...data,
        'userType': profile.userType,
        'email': profile.email,
        'username': profile.username,
      });
    }

    return profile;
  }

  static Future<UserProfileData> updateProfile(
    UserProfileData profile,
    String token,
  ) async {
    final url = apiUri('${profile.userType}/profile');
    final response = await http.put(
      url,
      headers: _headers(token),
      body: jsonEncode(_profileRequestBody(profile)),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update profile: ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>?;
    if (data != null) {
      return UserProfileData.fromJson({
        ...data,
        'userType': profile.userType,
        'email': profile.email,
        'username': profile.username,
      });
    }

    return profile;
  }

  static Future<UserProfileData> saveOrUpdateProfile(
    UserProfileData profile,
    String token,
  ) async {
    final existing = await fetchProfile(profile.userType, token);
    if (existing == null) {
      return createProfile(profile, token);
    }

    return updateProfile(profile, token);
  }
}
