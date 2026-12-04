import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/core/auth/auth_session.dart';
import 'package:hosanna/features/agenda/domain/agenda_models.dart';

void main() {
  test(
    'parses the new assignment union and ignores legacy category records',
    () {
      final assignments = AgendaResponsibility.parse([
        {
          'id': 'assignment-1',
          'definitionId': 'definition-1',
          'source': 'auto:rotate',
          'status': 'pending',
          'assignees': [
            {'type': 'member', 'memberId': 'member-1', 'notified': false},
            {'type': 'external', 'name': 'Guest musician', 'notified': true},
          ],
        },
        {
          'id': 'legacy',
          'categoryId': 'leader',
          'assignees': [
            {'name': 'Legacy name'},
          ],
        },
      ]);

      expect(assignments, hasLength(1));
      expect(assignments.single.definitionId, 'definition-1');
      expect(assignments.single.source, 'auto:rotate');
      expect(assignments.single.status, 'pending');
      expect(assignments.single.assignees, hasLength(2));
      expect(assignments.single.assignees.first.type, 'member');
      expect(assignments.single.assignees.first.memberId, 'member-1');
      expect(assignments.single.assignees.last.type, 'external');
      expect(assignments.single.assignees.last.name, 'Guest musician');
      expect(assignments.single.assignees.last.notified, isTrue);
    },
  );

  test('organization members resolve by Better Auth membership id', () {
    final organization = Organization.fromJson({
      'id': 'org-1',
      'name': 'Church',
      'slug': 'church',
      'members': [
        {
          'id': 'membership-1',
          'userId': 'user-1',
          'user': {
            'name': 'Ana Silva',
            'image': 'https://example.test/ana.png',
          },
        },
      ],
    });

    expect(organization.members.single.id, 'membership-1');
    expect(organization.members.single.userId, 'user-1');
    expect(organization.members.single.name, 'Ana Silva');
    expect(organization.members.single.image, 'https://example.test/ana.png');
  });
}
