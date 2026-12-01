import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/domain/auth_controller.dart';
import 'permission.dart';
import 'roles.dart';

export 'permission.dart';
export 'roles.dart';

/// Active organization membership roles for the signed-in user.
final memberRolesProvider = Provider<List<AppRole>>((ref) {
  return resolveRoles(ref.watch(authControllerProvider).memberRole);
});

@Deprecated('Use memberRolesProvider')
final memberRoleProvider = Provider<AppRole?>((ref) {
  final roles = ref.watch(memberRolesProvider);
  return roles.isEmpty ? null : roles.first;
});

/// Whether any active member role grants [permission].
bool can(WidgetRef ref, AppPermission permission) {
  return rolesHavePermission(ref.watch(memberRolesProvider), permission);
}

final canPermissionProvider =
    Provider.family<bool, AppPermission>((ref, permission) {
  return rolesHavePermission(ref.watch(memberRolesProvider), permission);
});
