enum UserRole {
  student,
  parent,
  teacher,
  mentor,
  centerRepresentative,
  administrator,
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.student:
        return 'O‘quvchi';
      case UserRole.parent:
        return 'Ota-ona';
      case UserRole.teacher:
        return 'O‘qituvchi';
      case UserRole.mentor:
        return 'Mentor';
      case UserRole.centerRepresentative:
        return 'Ta’lim markazi vakili';
      case UserRole.administrator:
        return 'Administrator';
    }
  }

  String get databaseValue {
    switch (this) {
      case UserRole.student:
        return 'student';
      case UserRole.parent:
        return 'parent';
      case UserRole.teacher:
        return 'teacher';
      case UserRole.mentor:
        return 'mentor';
      case UserRole.centerRepresentative:
        return 'center_representative';
      case UserRole.administrator:
        return 'administrator';
    }
  }
}

const List<UserRole> publicSignupRoles = [
  UserRole.student,
  UserRole.parent,
  UserRole.teacher,
  UserRole.mentor,
  UserRole.centerRepresentative,
];
