import 'permission.dart';

enum AppRole {
  owner('owner'),
  admin('admin'),
  orgAdmin('org.admin'),
  orgMember('org.member'),
  musicContributor('music.contributor'),
  musicEditor('music.editor'),
  musicLibrarian('music.librarian'),
  planningParticipant('planning.participant'),
  planningCoordinator('planning.coordinator'),
  planningAdministrator('planning.administrator'),
  planningLead('planning.lead'),
  planningManager('planning.manager'),
  platformAiUser('platform.ai-user'),
  platformNotifier('platform.notifier');

  const AppRole(this.id);

  final String id;

  static AppRole? tryParse(String? raw) {
    if (raw == null) return null;
    for (final role in AppRole.values) {
      if (role.id == raw.trim()) return role;
    }
    return null;
  }
}

const Map<AppRole, Map<String, Set<String>>> kRoleStatements = {
  AppRole.owner: {
    'song': {'create', 'access', 'update', 'delete', 'import'},
    'service': {'create', 'access', 'update', 'delete'},
    'folder': {'create', 'access', 'update', 'delete'},
    'collection': {'create', 'access', 'update', 'delete'},
    'agenda': {'create', 'access', 'update', 'delete'},
    'ai': {'manage', 'use'},
    'export': {'pdf'},
  },
  AppRole.admin: {
    'ai': {'manage', 'use'},
  },
  AppRole.orgAdmin: {
    'ai': {'manage', 'use'},
  },
  AppRole.orgMember: {
    'song': {'access'},
    'folder': {'access'},
    'service': {'access'},
    'collection': {'access'},
    'agenda': {'access'},
    'export': {'pdf'},
  },
  AppRole.musicContributor: {
    'song': {'create', 'access', 'update', 'import'},
  },
  AppRole.musicEditor: {
    'song': {'create', 'access', 'update', 'import'},
    'folder': {'create', 'access', 'update'},
    'collection': {'create', 'access', 'update'},
  },
  AppRole.musicLibrarian: {
    'song': {'create', 'access', 'update', 'delete', 'import'},
    'folder': {'create', 'access', 'update', 'delete'},
    'collection': {'create', 'access', 'update', 'delete'},
  },
  AppRole.planningParticipant: {
    'service': {'access', 'update'},
    'agenda': {'access', 'update'},
  },
  AppRole.planningCoordinator: {
    'service': {'create', 'access', 'update'},
    'agenda': {'create', 'access', 'update'},
  },
  AppRole.planningAdministrator: {
    'service': {'create', 'access', 'update', 'delete'},
    'agenda': {'create', 'access', 'update', 'delete'},
  },
  AppRole.planningLead: {},
  AppRole.planningManager: {},
  AppRole.platformAiUser: {
    'ai': {'use'},
  },
  AppRole.platformNotifier: {},
};

/// Parses the server's comma-joined roles, ignoring unknown tokens.
List<AppRole> resolveRoles(String? raw) {
  final parsed = <AppRole>[];
  for (final token in raw?.split(',') ?? const <String>[]) {
    final normalized = token.trim();
    final role = AppRole.tryParse(normalized) ?? switch (normalized) {
      'editor' => AppRole.musicEditor,
      'musician' => AppRole.musicContributor,
      'team-leader' || 'teamLeader' => AppRole.planningLead,
      'member' || 'guest' => AppRole.orgMember,
      _ => null,
    };
    if (role != null && !parsed.contains(role)) parsed.add(role);
  }
  if (parsed.contains(AppRole.owner)) return const [AppRole.owner];
  if (parsed.isEmpty) return const [AppRole.orgMember];
  if (!parsed.contains(AppRole.orgMember)) parsed.add(AppRole.orgMember);
  return parsed;
}

bool roleHasPermissions(AppRole? role, Iterable<AppPermission> permissions) {
  if (role == null) return false;
  final statements = kRoleStatements[role];
  if (statements == null) return false;
  for (final permission in permissions) {
    final actions = statements[permission.resource];
    if (actions == null || !actions.contains(permission.action)) return false;
  }
  return true;
}

bool rolesHavePermission(Iterable<AppRole> roles, AppPermission permission) =>
    roles.any((role) => roleHasPermission(role, permission));

bool roleHasPermission(AppRole? role, AppPermission permission) =>
    roleHasPermissions(role, [permission]);
