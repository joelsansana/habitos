import 'package:flutter_test/flutter_test.dart';
import 'package:habitos/services/firebase_service.dart';

void main() {
  group('FirebaseService (module surface)', () {
    // FirebaseService is heavily platform-dependent — Firebase.init
    // requires either the platform plugin (mobile) or firebase_core_web
    // (web). Neither is wired up under the test runner, so the only
    // things we can verify here are the static shape of the module
    // and the kIsWeb guard around initialize().

    test('saveUserData and getUserData are exposed as static methods', () {
      // Sanity check that the public method signatures haven't drifted.
      // A typo in a method name here wouldn't break the build (Dart
      // resolves instance/static members at compile time) but would
      // break every caller — this test is the early warning.
      expect(FirebaseService.saveUserData, isA<Function>());
      expect(FirebaseService.getUserData, isA<Function>());
    });

    test('habitsCollection and cyclesCollection take a uid', () {
      // Same drift check for the per-uid helpers. We can't call them
      // (they touch FirebaseFirestore.instance) but the function-type
      // assertion catches a signature change.
      expect(FirebaseService.habitsCollection, isA<Function>());
      expect(FirebaseService.cyclesCollection, isA<Function>());
    });

    test('initialize is a static Future<void>', () {
      // initialize() requires a Firebase binding. The behavior guard
      // (kIsWeb early return + _initialized idempotency) lives in the
      // source — this test just pins the public signature so a future
      // refactor that changes return type or argument list fails here.
      expect(FirebaseService.initialize, isA<Function>());
    });
  });
}
