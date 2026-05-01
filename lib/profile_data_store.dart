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

  String get displayName {
    final business = businessName?.trim();
    return business != null && business.isNotEmpty ? business : username;
  }
}

class UserProfileStore {
  UserProfileStore._();

  static final UserProfileStore instance = UserProfileStore._();
  UserProfileData? current;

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
    if (productCategories != null) {
      current!.productCategories = productCategories;
    }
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
}
