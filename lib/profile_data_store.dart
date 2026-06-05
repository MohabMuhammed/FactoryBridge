import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class FactoryProductOption {
  String productName;
  String unit;
  String price;
  String minimumOrder;
  String details;
  List<String> availableColors;
  List<String> availableSizes;
  String imageUrl; // ← ضيفي دي

  FactoryProductOption({
    required this.productName,
    required this.unit,
    required this.price,
    this.minimumOrder = '',
    this.details = '',
    this.imageUrl = '',
    List<String>? availableColors,
    List<String>? availableSizes,
  }) : availableColors = List.from(availableColors ?? []),
       availableSizes = List.from(availableSizes ?? []);

  factory FactoryProductOption.fromJson(Map<String, dynamic> json) {
    final colors = json['availableColors'];
    List<String> availableColors = const [];
    if (colors != null && colors is List) {
      availableColors = colors.map((e) => e.toString()).toList();
    }

    final sizes = json['availableSizes'];
    List<String> availableSizes = const [];
    if (sizes != null && sizes is List) {
      availableSizes = sizes.map((e) => e.toString()).toList();
    }

    return FactoryProductOption(
      productName: json['productName']?.toString() ?? '',
      unit: json['unit']?.toString() ?? '',
      price: json['price']?.toString() ?? '',
      minimumOrder: json['minimumOrder']?.toString() ?? '',
      details: json['details']?.toString() ?? '',
      availableColors: availableColors,
      availableSizes: availableSizes,
      imageUrl: json['imageUrl']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productName': productName,
      'unit': unit,
      'price': price,
      'minimumOrder': minimumOrder,
      'details': details,
      'availableColors': availableColors,
      'availableSizes': availableSizes,
     'imageUrl': imageUrl, // ← ضيفي دي

    };
  }

  bool get isValid => productName.trim().isNotEmpty && price.trim().isNotEmpty;
}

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
  double rating;
  List<FactoryProductOption> factoryProducts;
  // ✅ NEW: stores factory media URLs returned from backend
  List<String> mediaUrls;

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
    this.rating = 0.0,
    this.factoryProducts = const [],
    this.mediaUrls = const [],
  });

  factory UserProfileData.fromJson(Map<String, dynamic> json) {
    // Parse media array from backend
    List<String> mediaUrls = [];
    if (json['media'] is List) {
      mediaUrls = (json['media'] as List).map((e) => e.toString()).toList();
    }

    return UserProfileData(

      userType: json['userType']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      businessName:
          json['businessName']?.toString() ??
          json['brandName']?.toString() ??
          json['factoryName']?.toString(),
      profileImageUrl:
          json['profileImageUrl']?.toString() ??
          json['logo']?.toString() ??
          (mediaUrls.isNotEmpty ? mediaUrls.first : null),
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
      rating: () {
        final ratingValue =
            json['rating'] ??
            json['avgRating'] ??
            json['averageRating'] ??
            json['ratingAverage'] ??
            json['factoryRating'] ??
            json['average_rating'] ??
            json['rating_average'];

        if (ratingValue is num) return ratingValue.toDouble();
        if (ratingValue is String) return double.tryParse(ratingValue) ?? 0.0;
        return 0.0;
      }(),
      factoryProducts: json['factoryProducts'] is List
          ? (json['factoryProducts'] as List)
                .map(
                  (entry) => FactoryProductOption.fromJson(
                    Map<String, dynamic>.from(entry as Map),
                  ),
                )
                .toList()
          : [],
      mediaUrls: mediaUrls,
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
      'rating': rating,
      'factoryProducts': factoryProducts.map((e) => e.toJson()).toList(),
      'mediaUrls': mediaUrls,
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

  static const _keyToken = 'auth_token';
  static const _keyUserId = 'user_id';
  static const _keyUserType = 'user_type';
  static const _keyUsername = 'username';
  static const _keyEmail = 'email';
  static const _keyBusinessName = 'business_name';
  static const _keyProfileImageUrl = 'profile_image_url';
  static const _keyLocation = 'location';
  static const _keyDescription = 'description';
  static const _keyProductCategories = 'product_categories';
  static const _keyIndustry = 'industry';
  static const _keyContactInfo = 'contact_info';
  static const _keyProductionCapacity = 'production_capacity';
  static const _keyCertifications = 'certifications';
  static const _keyMachinery = 'machinery';
  static const _keyFactoryRating = 'factory_rating';
  static const _keyFactoryProducts = 'factory_products';
  // ✅ NEW key for media URLs
  static const _keyMediaUrls = 'media_urls';

  Future<void> saveSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (authToken != null) await prefs.setString(_keyToken, authToken!);
    if (userId != null) await prefs.setString(_keyUserId, userId!);

    if (current != null) {
      await prefs.setString(_keyUserType, current!.userType);
      await prefs.setString(_keyUsername, current!.username);
      await prefs.setString(_keyEmail, current!.email);
      if (current!.businessName != null) {
        await prefs.setString(_keyBusinessName, current!.businessName!);
      }
      if (current!.profileImageUrl != null) {
        await prefs.setString(_keyProfileImageUrl, current!.profileImageUrl!);
      }
      if (current!.location != null) {
        await prefs.setString(_keyLocation, current!.location!);
      }
      if (current!.description != null) {
        await prefs.setString(_keyDescription, current!.description!);
      }
      if (current!.productCategories != null) {
        await prefs.setString(
          _keyProductCategories,
          current!.productCategories!,
        );
      }
      if (current!.industry != null) {
        await prefs.setString(_keyIndustry, current!.industry!);
      }
      if (current!.contactInfo != null) {
        await prefs.setString(_keyContactInfo, current!.contactInfo!);
      }
      if (current!.productionCapacity != null) {
        await prefs.setString(
          _keyProductionCapacity,
          current!.productionCapacity!,
        );
      }
      if (current!.certifications != null) {
        await prefs.setString(_keyCertifications, current!.certifications!);
      }
      if (current!.machinery != null) {
        await prefs.setString(_keyMachinery, current!.machinery!);
      }
      if (current!.factoryProducts.isNotEmpty) {
        await prefs.setString(
          _keyFactoryProducts,
          jsonEncode(current!.factoryProducts.map((e) => e.toJson()).toList()),
        );
      } else {
        await prefs.remove(_keyFactoryProducts);
      }
      if (current!.rating > 0) {
        await prefs.setDouble(_keyFactoryRating, current!.rating);
      } else {
        await prefs.remove(_keyFactoryRating);
      }
      // ✅ Save media URLs
      if (current!.mediaUrls.isNotEmpty) {
        await prefs.setString(_keyMediaUrls, jsonEncode(current!.mediaUrls));
      } else {
        await prefs.remove(_keyMediaUrls);
      }
    }
  }

  Future<String?> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    authToken = prefs.getString(_keyToken);
    userId = prefs.getString(_keyUserId);

    final userType = prefs.getString(_keyUserType);
    final username = prefs.getString(_keyUsername) ?? '';
    final email = prefs.getString(_keyEmail) ?? '';
    final businessName = prefs.getString(_keyBusinessName);
    final profileImageUrl = prefs.getString(_keyProfileImageUrl);
    final location = prefs.getString(_keyLocation);
    final description = prefs.getString(_keyDescription);
    final productCategories = prefs.getString(_keyProductCategories);
    final industry = prefs.getString(_keyIndustry);
    final contactInfo = prefs.getString(_keyContactInfo);
    final productionCapacity = prefs.getString(_keyProductionCapacity);
    final certifications = prefs.getString(_keyCertifications);
    final machinery = prefs.getString(_keyMachinery);
    final rating = prefs.getDouble(_keyFactoryRating) ?? 0.0;
    final factoryProductsJson = prefs.getString(_keyFactoryProducts);
    final mediaUrlsJson = prefs.getString(_keyMediaUrls);

    if (authToken != null && authToken!.isNotEmpty && userType != null) {
      current = UserProfileData(
        userType: userType,
        username: username,
        email: email,
        businessName: businessName,
        profileImageUrl: profileImageUrl,
        location: location,
        description: description,
        productCategories: productCategories,
        industry: industry,
        contactInfo: contactInfo,
        productionCapacity: productionCapacity,
        certifications: certifications,
        machinery: machinery,
        rating: rating,
        factoryProducts: factoryProductsJson != null
            ? (jsonDecode(factoryProductsJson) as List)
                  .map(
                    (entry) => FactoryProductOption.fromJson(
                      Map<String, dynamic>.from(entry as Map),
                    ),
                  )
                  .toList()
            : const [],
        // ✅ Load saved media URLs
        mediaUrls: mediaUrlsJson != null
            ? (jsonDecode(mediaUrlsJson) as List)
                  .map((e) => e.toString())
                  .toList()
            : const [],
      );
      return userType;
    }
    return null;
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserType);
    await prefs.remove(_keyUsername);
    await prefs.remove(_keyEmail);
    await prefs.remove(_keyBusinessName);
    await prefs.remove(_keyProfileImageUrl);
    await prefs.remove(_keyLocation);
    await prefs.remove(_keyDescription);
    await prefs.remove(_keyProductCategories);
    await prefs.remove(_keyIndustry);
    await prefs.remove(_keyContactInfo);
    await prefs.remove(_keyProductionCapacity);
    await prefs.remove(_keyCertifications);
    await prefs.remove(_keyMachinery);
    await prefs.remove(_keyFactoryProducts);
    await prefs.remove(_keyMediaUrls);
    authToken = null;
    userId = null;
    current = null;
  }

  void setAuthToken(String? token) => authToken = token;
  void setUserId(String? id) => userId = id;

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
    if (businessName != null) current!.businessName = businessName;
    if (profileImageUrl != null) current!.profileImageUrl = profileImageUrl;
    if (location != null) current!.location = location;
    if (description != null) current!.description = description;
    if (productCategories != null)
      current!.productCategories = productCategories;
  }

  void updateBrandFields({String? industry, String? contactInfo}) {
    if (current == null) return;
    current!.industry = industry;
    current!.contactInfo = contactInfo;
  }

  void updateFactoryFields({
    String? productionCapacity,
    String? certifications,
    String? machinery,
  }) {
    if (current == null) return;
    current!.productionCapacity = productionCapacity;
    current!.certifications = certifications;
    current!.machinery = machinery;
  }

  void updateFactoryProducts(List<FactoryProductOption> products) {
    if (current == null) return;
    current!.factoryProducts = products;
  }

  // ✅ NEW: update media URLs after successful upload
  void updateMediaUrls(List<String> urls) {
    if (current == null) return;
    current!.mediaUrls = urls;
    if (urls.isNotEmpty && current!.profileImageUrl == null) {
      current!.profileImageUrl = urls.first;
    }
  }
}
