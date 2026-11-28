
import 'user_role.dart';

class UserModel {
  final String id;
  final String firstName;
  final String lastName;
  final String? phoneNumber;
  final String? email;
  final DateTime? birthDate;
  final List<UserRole> roles;
  final DateTime createdAt;
  final bool isActive;

  const UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.phoneNumber,
    this.email,
    this.birthDate,
    required this.roles,
    required this.createdAt,
    this.isActive = true,
  });

  String get fullName => '$firstName $lastName'.trim();

  bool hasRole(UserRole role) => roles.contains(role);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'phoneNumber': phoneNumber,
      'email': email,
      'birthDate': birthDate?.toIso8601String(),
      'roles': roles.map((role) => role.name).toList(),
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      phoneNumber: json['phoneNumber'] as String?,
      email: json['email'] as String?,
      birthDate: json['birthDate'] == null
          ? null
          : DateTime.parse(json['birthDate'] as String),
      roles: (json['roles'] as List<dynamic>)
          .map(
            (role) => UserRole.values.firstWhere(
              (item) => item.name == role,
        ),
      )
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  UserModel copyWith({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? email,
    DateTime? birthDate,
    List<UserRole>? roles,
    bool? isActive,
  }) {
    return UserModel(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      birthDate: birthDate ?? this.birthDate,
      roles: roles ?? this.roles,
      createdAt: createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}
