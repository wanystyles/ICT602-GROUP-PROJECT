class UserModel {
  final String userId;
  final String fullName;
  final String username;
  final String email;
  final String role;
  final String memberSince;
  final int totalReports;
  final int animalsRescued;

  const UserModel({
    required this.userId,
    required this.fullName,
    required this.username,
    required this.email,
    this.role = 'Community Rescuer',
    this.memberSince = '2026',
    this.totalReports = 0,
    this.animalsRescued = 0,
  });

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: (json['user_id'] ?? json['userId'] ?? '').toString(),
      fullName: (json['full_name'] ?? json['fullName'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? 'Community Rescuer').toString(),
      memberSince: (json['member_since'] ?? json['memberSince'] ?? '2026')
          .toString(),
      totalReports:
          int.tryParse((json['total_reports'] ?? json['totalReports'] ?? 0).toString()) ??
              0,
      animalsRescued:
          int.tryParse((json['animals_rescued'] ?? json['animalsRescued'] ?? 0).toString()) ??
              0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'full_name': fullName,
      'username': username,
      'email': email,
      'role': role,
      'member_since': memberSince,
      'total_reports': totalReports,
      'animals_rescued': animalsRescued,
    };
  }
}
