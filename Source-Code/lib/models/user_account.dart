class UserAccount {
  const UserAccount({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.passwordHash,
    required this.passwordSalt,
    required this.hashIterations,
    required this.createdAt,
    this.isVerified = false,
    this.avatarHex = 0xFF0E7C66,
    this.photoBase64,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String passwordHash;
  final String passwordSalt;
  final int hashIterations;
  final DateTime createdAt;
  final bool isVerified;
  final int avatarHex;
  final String? photoBase64;

  UserAccount copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? passwordHash,
    String? passwordSalt,
    int? hashIterations,
    DateTime? createdAt,
    bool? isVerified,
    int? avatarHex,
    String? photoBase64,
  }) {
    return UserAccount(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      passwordHash: passwordHash ?? this.passwordHash,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      hashIterations: hashIterations ?? this.hashIterations,
      createdAt: createdAt ?? this.createdAt,
      isVerified: isVerified ?? this.isVerified,
      avatarHex: avatarHex ?? this.avatarHex,
      photoBase64: photoBase64 ?? this.photoBase64,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'passwordHash': passwordHash,
        'passwordSalt': passwordSalt,
        'hashIterations': hashIterations,
        'createdAt': createdAt.toIso8601String(),
        'isVerified': isVerified,
        'avatarHex': avatarHex,
        'photoBase64': photoBase64,
      };

  factory UserAccount.fromJson(Map<String, dynamic> json) => UserAccount(
        id: json['id'] as String,
        fullName: (json['fullName'] as String?) ?? '',
        email: (json['email'] as String?) ?? '',
        phone: (json['phone'] as String?) ?? '',
        passwordHash: (json['passwordHash'] as String?) ?? '',
        passwordSalt: (json['passwordSalt'] as String?) ?? '',
        hashIterations: (json['hashIterations'] as num?)?.toInt() ?? 12000,
        createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
            DateTime.now(),
        isVerified: (json['isVerified'] as bool?) ?? false,
        avatarHex: (json['avatarHex'] as num?)?.toInt() ?? 0xFF0E7C66,
        photoBase64: json['photoBase64'] as String?,
      );
}
