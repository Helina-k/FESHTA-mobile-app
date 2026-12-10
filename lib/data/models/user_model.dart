enum UserRole {
  customer('Customer'),
  admin('Administrator'),
  operations('Operations Staff');

  const UserRole(this.label);
  final String label;
}

class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    this.isActive = true,
    this.avatarInitials,
    this.department,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final UserRole role;
  final bool isActive;
  final String? avatarInitials;
  final String? department;

  String get initials {
    if (avatarInitials != null && avatarInitials!.isNotEmpty) {
      return avatarInitials!;
    }
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : 'F';
  }

  AppUser copyWith({
    String? fullName,
    String? email,
    String? phone,
    UserRole? role,
    bool? isActive,
    String? department,
  }) {
    return AppUser(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      avatarInitials: avatarInitials,
      department: department ?? this.department,
    );
  }
}
