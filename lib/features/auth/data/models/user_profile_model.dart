import '../../domain/entities/user_profile.dart';

final class UserProfileModel extends UserProfile {
  UserProfileModel({
    required super.id,
    required super.username,
    required super.nama,
    required super.role,
    required super.createdAt,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] as String,
      username: (json['username'] as String? ?? '').trim(),
      nama: (json['nama'] as String? ?? '').trim(),
      role: (json['role'] as String? ?? 'staf').trim().toLowerCase(),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'nama': nama,
      'role': role,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
