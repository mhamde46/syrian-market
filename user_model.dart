class UserModel {
  final String uid;
  final String email;
  final String username;
  final String phoneNumber;
  final String city;
  final String accountLevel;
  final double sellerRating;
  final double buyerRating;
  final int successfulSalesCount;
  final DateTime createdAt;
  final String? profileImageUrl;

  UserModel({
    required this.uid,
    required this.email,
    required this.username,
    required this.phoneNumber,
    required this.city,
    this.accountLevel = 'عادي',
    this.sellerRating = 0.0,
    this.buyerRating = 0.0,
    this.successfulSalesCount = 0,
    required this.createdAt,
    this.profileImageUrl,
  });

  // Convert UserModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'username': username,
      'phoneNumber': phoneNumber,
      'city': city,
      'accountLevel': accountLevel,
      'sellerRating': sellerRating,
      'buyerRating': buyerRating,
      'successfulSalesCount': successfulSalesCount,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'profileImageUrl': profileImageUrl,
    };
  }

  // Create UserModel from Firestore Map
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      username: map['username'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      city: map['city'] ?? '',
      accountLevel: map['accountLevel'] ?? 'عادي',
      sellerRating: (map['sellerRating'] ?? 0.0).toDouble(),
      buyerRating: (map['buyerRating'] ?? 0.0).toDouble(),
      successfulSalesCount: map['successfulSalesCount'] ?? 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      profileImageUrl: map['profileImageUrl'],
    );
  }

  // Create a copy of UserModel with updated fields
  UserModel copyWith({
    String? uid,
    String? email,
    String? username,
    String? phoneNumber,
    String? city,
    String? accountLevel,
    double? sellerRating,
    double? buyerRating,
    int? successfulSalesCount,
    DateTime? createdAt,
    String? profileImageUrl,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      username: username ?? this.username,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      city: city ?? this.city,
      accountLevel: accountLevel ?? this.accountLevel,
      sellerRating: sellerRating ?? this.sellerRating,
      buyerRating: buyerRating ?? this.buyerRating,
      successfulSalesCount: successfulSalesCount ?? this.successfulSalesCount,
      createdAt: createdAt ?? this.createdAt,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }

  @override
  String toString() {
    return 'UserModel(uid: $uid, email: $email, username: $username, phoneNumber: $phoneNumber, city: $city, accountLevel: $accountLevel, sellerRating: $sellerRating, buyerRating: $buyerRating, successfulSalesCount: $successfulSalesCount, createdAt: $createdAt, profileImageUrl: $profileImageUrl)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is UserModel &&
      other.uid == uid &&
      other.email == email &&
      other.username == username &&
      other.phoneNumber == phoneNumber &&
      other.city == city &&
      other.accountLevel == accountLevel &&
      other.sellerRating == sellerRating &&
      other.buyerRating == buyerRating &&
      other.successfulSalesCount == successfulSalesCount &&
      other.createdAt == createdAt &&
      other.profileImageUrl == profileImageUrl;
  }

  @override
  int get hashCode {
    return uid.hashCode ^
      email.hashCode ^
      username.hashCode ^
      phoneNumber.hashCode ^
      city.hashCode ^
      accountLevel.hashCode ^
      sellerRating.hashCode ^
      buyerRating.hashCode ^
      successfulSalesCount.hashCode ^
      createdAt.hashCode ^
      profileImageUrl.hashCode;
  }
}

