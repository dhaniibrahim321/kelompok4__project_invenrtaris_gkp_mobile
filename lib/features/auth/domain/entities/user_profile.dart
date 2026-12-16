class UserProfile {
  UserProfile({
    required this.id,
    required this.username,
    required this.nama,
    required this.role,
    required this.createdAt,
  });

  final String id;
  final String username;
  final String nama;
  final String role;
  final DateTime createdAt;

  bool get isAdmin => role.toLowerCase() == 'admin';
  bool get isStaf => role.toLowerCase() == 'staf';

  String get roleLabel => isAdmin ? 'Admin' : 'Staf';

  String get initial {
    final trimmed = nama.trim();
    if (trimmed.isEmpty) return 'U';
    return trimmed[0].toUpperCase();
  }
}
