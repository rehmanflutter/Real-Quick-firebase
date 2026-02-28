class UserModel {
  /// Plan types stored in Firestore: free (default), monthly, yearly.
  static const String planFree = 'free';
  static const String planMonthly = 'monthly';
  static const String planYearly = 'yearly';

  final String uid;
  final String name;
  final String email;
  final String phone;
  final bool isPremium;
  /// Plan user bought: [planFree], [planMonthly], or [planYearly]. Default [planFree].
  final String subscriptionType;
  /// If true, user cannot login. Default false.
  final bool isBlocked;
  final String? profileImage;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    this.isPremium = false,
    this.subscriptionType = planFree,
    this.isBlocked = false,
    this.profileImage,
    required this.createdAt,
  });

  // ── Convert to Map (for Firestore) ──
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'isPremium': isPremium,
      'subscriptionType': subscriptionType,
      'isBlocked': isBlocked,
      'profileImage': profileImage ?? '',
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // ── Create from Map (from Firestore) ──.
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      isPremium: map['isPremium'] ?? false,
      subscriptionType: map['subscriptionType']?.toString() ?? planFree,
      isBlocked: map['isBlocked'] ?? false,
      profileImage: map['profileImage'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  // ── Copy With (for updates) ──.
  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    bool? isPremium,
    String? subscriptionType,
    bool? isBlocked,
    String? profileImage,
    DateTime? createdAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      isPremium: isPremium ?? this.isPremium,
      subscriptionType: subscriptionType ?? this.subscriptionType,
      isBlocked: isBlocked ?? this.isBlocked,
      profileImage: profileImage ?? this.profileImage,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
