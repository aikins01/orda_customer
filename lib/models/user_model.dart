import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class User {
  @HiveField(0)
  final String userId;

  @HiveField(1)
  final String phone;

  @HiveField(2)
  final String? socialMediaId;

  @HiveField(3)
  final String? email;

  @HiveField(4)
  final String fullname;

  @HiveField(5)
  final String username;

  @HiveField(6)
  final String? profilePictureUrl;

  @HiveField(7)
  final String? publicId;

  @HiveField(8)
  final String? bio;

  @HiveField(9)
  final String createdAt;

  @HiveField(10)
  final String updatedAt;

  @HiveField(11)
  final bool isActive;

  @HiveField(12)
  final String? lastLogin;

  @HiveField(13)
  final String role;

  User({
    required this.userId,
    required this.phone,
    this.socialMediaId,
    this.email,
    required this.fullname,
    required this.username,
    this.profilePictureUrl,
    this.publicId,
    this.bio,
    required this.createdAt,
    required this.updatedAt,
    required this.isActive,
    this.lastLogin,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['userId'] ?? '',
      phone: json['phone'] ?? '',
      socialMediaId: json['socialMediaId'],
      email: json['email'],
      fullname: json['fullname'] ?? '',
      username: json['username'] ?? '',
      profilePictureUrl: json['profilePictureUrl'],
      publicId: json['public_id'],
      bio: json['bio'],
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      isActive: json['isActive'] ?? false,
      lastLogin: json['lastLogin'],
      role: json['role'] ?? 'customer',
    );
  }

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'phone': phone,
        'socialMediaId': socialMediaId,
        'email': email,
        'fullname': fullname,
        'username': username,
        'profilePictureUrl': profilePictureUrl,
        'public_id': publicId,
        'bio': bio,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'isActive': isActive,
        'lastLogin': lastLogin,
        'role': role,
      };

  User copyWith({
    String? userId,
    String? phone,
    String? socialMediaId,
    String? email,
    String? fullname,
    String? username,
    String? profilePictureUrl,
    String? publicId,
    String? bio,
    String? createdAt,
    String? updatedAt,
    bool? isActive,
    String? lastLogin,
    String? role,
  }) {
    return User(
      userId: userId ?? this.userId,
      phone: phone ?? this.phone,
      socialMediaId: socialMediaId ?? this.socialMediaId,
      email: email ?? this.email,
      fullname: fullname ?? this.fullname,
      username: username ?? this.username,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      publicId: publicId ?? this.publicId,
      bio: bio ?? this.bio,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      lastLogin: lastLogin ?? this.lastLogin,
      role: role ?? this.role,
    );
  }
}

class UserAdapter extends TypeAdapter<User> {
  @override
  final int typeId = 0;

  @override
  User read(BinaryReader reader) {
    final userId = reader.readString();
    final phone = reader.readString();
    final socialMediaId = reader.readString();
    final email = reader.readString();
    final fullname = reader.readString();
    final username = reader.readString();
    final profilePictureUrl = reader.readString();
    final publicId = reader.readString();
    final bio = reader.readString();
    final createdAt = reader.readString();
    final updatedAt = reader.readString();
    final isActive = reader.readBool();
    final lastLogin = reader.readString();
    final role = reader.readString();

    return User(
      userId: userId,
      phone: phone,
      socialMediaId: socialMediaId.isEmpty ? null : socialMediaId,
      email: email.isEmpty ? null : email,
      fullname: fullname,
      username: username,
      profilePictureUrl: profilePictureUrl.isEmpty ? null : profilePictureUrl,
      publicId: publicId.isEmpty ? null : publicId,
      bio: bio.isEmpty ? null : bio,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isActive: isActive,
      lastLogin: lastLogin.isEmpty ? null : lastLogin,
      role: role,
    );
  }

  @override
  void write(BinaryWriter writer, User obj) {
    writer
      ..writeString(obj.userId)
      ..writeString(obj.phone)
      ..writeString(obj.socialMediaId ?? '')
      ..writeString(obj.email ?? '')
      ..writeString(obj.fullname)
      ..writeString(obj.username)
      ..writeString(obj.profilePictureUrl ?? '')
      ..writeString(obj.publicId ?? '')
      ..writeString(obj.bio ?? '')
      ..writeString(obj.createdAt)
      ..writeString(obj.updatedAt)
      ..writeBool(obj.isActive)
      ..writeString(obj.lastLogin ?? '')
      ..writeString(obj.role);
  }
}