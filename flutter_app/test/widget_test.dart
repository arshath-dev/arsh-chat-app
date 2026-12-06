import 'package:flutter_test/flutter_test.dart';
import 'package:arsh_chat/shared/models/profile.dart';

void main() {
  group('Profile', () {
    test('parses a snake_case profiles row', () {
      final p = Profile.fromJson({
        'id': 'u1',
        'username': 'arsh',
        'display_name': 'Arsh',
        'profile_completed_at': '2026-01-01T00:00:00Z',
        'is_suspended': false,
      });
      expect(p.displayName, 'Arsh');
      expect(p.isComplete, isTrue);
      expect(p.nameOrUsername, 'Arsh');
    });

    test('a fresh signup row (no username yet) is incomplete', () {
      final p = Profile.fromJson({'id': 'u2', 'username': null, 'display_name': null});
      expect(p.isComplete, isFalse);
      expect(p.nameOrUsername, 'Unknown');
    });
  });
}
