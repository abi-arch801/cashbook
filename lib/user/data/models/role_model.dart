import 'permission_model.dart';

class RoleModel {
  final String name;
  final String label;
  final String description;
  final List<PermissionModel> permissions;

  const RoleModel({
    required this.name,
    required this.label,
    required this.description,
    required this.permissions,
  });

  bool hasPermission(String module, String action) =>
      permissions.any((p) => p.module == module && p.action == action);
}
