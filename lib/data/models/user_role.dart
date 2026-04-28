enum UserRole {
  buyer,
  dealer,
}

extension UserRoleX on UserRole {
  String get value {
    switch (this) {
      case UserRole.buyer:
        return 'buyer';
      case UserRole.dealer:
        return 'dealer';
    }
  }

  static UserRole fromValue(String? value) {
    switch (value) {
      case 'dealer':
        return UserRole.dealer;
      case 'buyer':
      default:
        return UserRole.buyer;
    }
  }
}
