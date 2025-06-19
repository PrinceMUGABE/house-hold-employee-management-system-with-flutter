enum UserRole { 
  houseHolder, 
  houseHelper,
  admin
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.houseHolder:
        return 'House Holder';
      case UserRole.houseHelper:
        return 'House Helper';
      case UserRole.admin:
        return 'Admin';
    }
  }
  
  String get description {
    switch (this) {
      case UserRole.houseHolder:
        return 'Looking for help';
      case UserRole.houseHelper:
        return 'Offering services';

      case UserRole.admin:
        return 'System Admin';
    }
  }
}