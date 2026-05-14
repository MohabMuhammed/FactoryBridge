import 'package:shared_preferences/shared_preferences.dart';

class UserProfileData {
  final String userType;
  String username;
  String email;
  String? businessName;
  String? profileImageUrl;
  String? location;
  String? description;
  String? productCategories;
  String? industry;
  String? contactInfo;
  String? productionCapacity;
  String? certifications;
  String? machinery;

  UserProfileData({
    required this.userType,
    required this.username,
    required this.email,
    this.businessName,
    this.profileImageUrl,
    this.location,
    this.description,
    this.productCategories,
    this.industry,
    this.contactInfo,
    this.productionCapacity,
    this.certifications,
    this.machinery,
  });

  factory UserProfileData.fromJson(Map<String, dynamic> json) {
    return UserProfileData(
      userType: json['userType']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      businessName:
          json['businessName']?.toString() ??
          json['brandName']?.toString() ??
          json['factoryName']?.toString(),
      profileImageUrl: json['profileImageUrl']?.toString(),
      location: json['location']?.toString(),
      description: json['description']?.toString(),
      productCategories: json['productCategories']?.toString(),
      industry: json['industry']?.toString(),
      contactInfo:
          json['contactInfo']?.toString() ??
          json['contactInformation']?.toString(),
      productionCapacity: json['productionCapacity']?.toString(),
      certifications: json['certifications']?.toString(),
      machinery: json['machinery']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userType': userType,
      'username': username,
      'email': email,
      'businessName': businessName,
      'profileImageUrl': profileImageUrl,
      'location': location,
      'description': description,
      'productCategories': productCategories,
      'industry': industry,
      'contactInfo': contactInfo,
      'productionCapacity': productionCapacity,
      'certifications': certifications,
      'machinery': machinery,
    };
  }

  String get displayName {
    final business = businessName?.trim();
    return business != null && business.isNotEmpty ? business : username;
  }
}

class UserProfileStore {
  UserProfileStore._();

  static final UserProfileStore instance = UserProfileStore._();
  UserProfileData? current;
  String? authToken;
  String? userId;

  String? get userName => current?.displayName;
  bool get isAuthenticated => authToken != null && authToken!.isNotEmpty;

  // ✅ Keys
  static const _keyToken    = 'auth_token';
  static const _keyUserId   = 'user_id';
  static const _keyUserType = 'user_type';
  static const _keyUsername = 'username';
  static const _keyEmail    = 'email';

  // ✅ حفظ بيانات الـ session في SharedPreferences
  Future<void> saveSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (authToken != null)         await prefs.setString(_keyToken,    authToken!);
    if (userId != null)            await prefs.setString(_keyUserId,   userId!);
    if (current?.userType != null) await prefs.setString(_keyUserType, current!.userType);
    if (current?.username != null) await prefs.setString(_keyUsername, current!.username);
    if (current?.email != null)    await prefs.setString(_keyEmail,    current!.email);
  }

  // ✅ تحميل الـ session عند فتح الـ app - بيرجع userType لو موجود أو null
  Future<String?> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    authToken = prefs.getString(_keyToken);
    userId    = prefs.getString(_keyUserId);

    final userType = prefs.getString(_keyUserType);
    final username = prefs.getString(_keyUsername) ?? '';
    final email    = prefs.getString(_keyEmail)    ?? '';

    if (authToken != null && authToken!.isNotEmpty && userType != null) {
      current = UserProfileData(
        userType: userType,
        username: username,
        email: email,
      );
      return userType;
    }
    return null;
  }

  // ✅ مسح الـ session عند الـ logout
  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserType);
    await prefs.remove(_keyUsername);
    await prefs.remove(_keyEmail);
    authToken = null;
    userId    = null;
    current   = null;
  }

  void setAuthToken(String? token) {
    authToken = token;
  }

  void setUserId(String? id) {
    userId = id;
  }

  void initialize({
    required String userType,
    required String username,
    required String email,
  }) {
    current = UserProfileData(
      userType: userType,
      username: username,
      email: email,
    );
  }

  void updateCommonFields({
    String? businessName,
    String? profileImageUrl,
    String? location,
    String? description,
    String? productCategories,
  }) {
    if (current == null) return;
    if (businessName != null)       current!.businessName = businessName;
    if (profileImageUrl != null)    current!.profileImageUrl = profileImageUrl;
    if (location != null)           current!.location = location;
    if (description != null)        current!.description = description;
    if (productCategories != null)  current!.productCategories = productCategories;
  }

  void updateBrandFields({String? industry, String? contactInfo}) {
    if (current == null) return;
    current!.industry    = industry;
    current!.contactInfo = contactInfo;
  }

  void updateFactoryFields({
    String? productionCapacity,
    String? certifications,
    String? machinery,
  }) {
    if (current == null) return;
    current!.productionCapacity = productionCapacity;
    current!.certifications     = certifications;
    current!.machinery          = machinery;
  }
}