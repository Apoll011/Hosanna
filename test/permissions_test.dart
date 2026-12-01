import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/core/permissions/permission.dart';
import 'package:hosanna/core/permissions/roles.dart';
import 'package:hosanna/features/setup/data/setup_controller.dart';
import 'package:hosanna/features/setup/domain/setup_draft.dart';

void main() {
  group('resolveRoles', () {
    test('parses CSV roles and ignores whitespace and unknown entries', () {
      expect(
        resolveRoles(' org.member, music.editor, unknown, music.editor '),
        [AppRole.orgMember, AppRole.musicEditor],
      );
    });

    test('owner stays exclusive', () {
      expect(
        resolveRoles('org.member,music.editor,owner'),
        [AppRole.owner],
      );
    });

    test('empty or unknown assignments fall back to baseline', () {
      expect(resolveRoles('unknown,,removed'), [AppRole.orgMember]);
      expect(resolveRoles(null), [AppRole.orgMember]);
    });

    test('keeps legacy single-role compatibility', () {
      expect(resolveRoles('musician'), [AppRole.musicContributor, AppRole.orgMember]);
      expect(resolveRoles('editor'), [AppRole.musicEditor, AppRole.orgMember]);
      expect(resolveRoles('member'), [AppRole.orgMember]);
    });
  });

  group('permission union', () {
    test('grants a permission when any role grants it', () {
      expect(
        rolesHavePermission(
          resolveRoles('org.member,music.editor'),
          AppPermission.songUpdate,
        ),
        true,
      );
    });

    test('owner grants every declared permission', () {
      expect(
        rolesHavePermission([AppRole.owner], AppPermission.songDelete),
        true,
      );
      expect(
        rolesHavePermission([AppRole.owner], AppPermission.aiManage),
        true,
      );
      expect(
        rolesHavePermission([AppRole.owner], AppPermission.serviceAccess),
        true,
      );
    });

    test('content access follows the active role grants', () {
      final member = resolveRoles('org.member');
      final editor = resolveRoles('org.member,music.editor');

      expect(rolesHavePermission(member, AppPermission.serviceAccess), true);
      expect(rolesHavePermission(member, AppPermission.collectionAccess), true);
      expect(rolesHavePermission(member, AppPermission.agendaAccess), true);
      expect(rolesHavePermission(member, AppPermission.folderAccess), false);
      expect(rolesHavePermission(editor, AppPermission.folderAccess), true);
      expect(
        rolesHavePermission([
          AppRole.platformNotifier,
        ], AppPermission.serviceAccess),
        false,
      );
    });

    test('governance admin is not a music or content superuser', () {
      expect(
        rolesHavePermission([AppRole.orgAdmin], AppPermission.songUpdate),
        false,
      );
      expect(
        rolesHavePermission([AppRole.orgAdmin], AppPermission.aiManage),
        true,
      );
    });

    test('unknown-only roles fall back to baseline denial of elevated access', () {
      expect(
        rolesHavePermission(resolveRoles('unknown'), AppPermission.songAccess),
        true,
      );
      expect(
        rolesHavePermission(resolveRoles('unknown'), AppPermission.songUpdate),
        false,
      );
    });
  });

  group('invite setup mapping', () {
    test('maps a new leadership CSV role to leader setup', () {
      expect(
        SetupController.roleFromInvite('org.member,planning.lead'),
        SetupRole.leader,
      );
    });

    test('maps additive musician roles to musician setup', () {
      expect(
        SetupController.roleFromInvite('org.member,music.contributor'),
        SetupRole.musician,
      );
    });
  });
}
