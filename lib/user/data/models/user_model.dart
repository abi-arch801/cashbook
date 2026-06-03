import 'role_model.dart';
import 'scope_model.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String position;
  final String department;
  final RoleModel role;
  final ScopeModel scope;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastLogin;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.position,
    required this.department,
    required this.role,
    required this.scope,
    required this.isActive,
    required this.createdAt,
    this.lastLogin,
  });
}
