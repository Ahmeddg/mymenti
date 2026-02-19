enum UserRole {
  presenter,
  audience,
  none,
}

extension UserRoleExtension on UserRole {
  String get name {
    switch (this) {
      case UserRole.presenter:
        return 'presenter';
      case UserRole.audience:
        return 'audience';
      case UserRole.none:
        return 'none';
    }
  }

  static UserRole fromString(String role) {
    switch (role.toLowerCase()) {
      case 'presenter':
        return UserRole.presenter;
      case 'audience':
        return UserRole.audience;
      default:
        return UserRole.none;
    }
  }
}
