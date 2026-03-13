/// User model supporting admin, marker, and user roles.
class AdminUser {
  final String id;
  final String email;
  final String name;
  final String token;
  final String role;       // 'admin', 'marker', or 'user'
  final String? campusId;  // non-null for marker role

  AdminUser({
    required this.id,
    required this.email,
    required this.name,
    required this.token,
    required this.role,
    this.campusId,
  });

  bool get isAdmin => role == 'admin';
  bool get isMarker => role == 'marker';
  bool get isUser => role == 'user';

  factory AdminUser.fromJson(Map<String, dynamic> json, String token) {
    return AdminUser(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      token: token,
      role: json['role'] ?? 'user',
      campusId: json['campusId']?.toString(),
    );
  }
}
