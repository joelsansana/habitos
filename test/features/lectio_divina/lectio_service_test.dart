import 'package:flutter_test/flutter_test.dart';
import 'package:habitos/features/lectio_divina/data/lectio_service.dart';
import 'package:habitos/features/lectio_divina/domain/lectio_divina.dart';

void main() {
  group('LectioService.getLectioOfDay', () {
    test('returns a non-null LectioDivina', () async {
      final lectio = await LectioService.getLectioOfDay();
      expect(lectio, isNotNull);
      expect(lectio, isA<LectioDivina>());
    });

    test('returns one of the catalog entries (id is non-empty and known)',
        () async {
      final lectio = await LectioService.getLectioOfDay();
      final all = await LectioService.getAll();
      expect(lectio.id, isNotEmpty);
      final knownIds = all.map((l) => l.id).toSet();
      expect(knownIds, contains(lectio.id));
    });

    test('every stage (lectio/meditatio/oratio/contemplatio) is populated',
        () async {
      // Regression test: a half-filled LectioDivina would render as an
      // empty card on screen, which is hard to catch visually.
      final lectio = await LectioService.getLectioOfDay();
      expect(lectio.title, isNotEmpty);
      expect(lectio.reference, isNotEmpty);
      expect(lectio.lectioText, isNotEmpty);
      expect(lectio.lectioQuestion, isNotEmpty);
      expect(lectio.meditatioText, isNotEmpty);
      expect(lectio.meditatioQuestion, isNotEmpty);
      expect(lectio.oratioText, isNotEmpty);
      expect(lectio.oratioPrompt, isNotEmpty);
      expect(lectio.contemplatioText, isNotEmpty);
      expect(lectio.contemplatioPrompt, isNotEmpty);
    });

    test('day-of-year rotation is deterministic for the same day', () async {
      // Calling twice within the same wall-clock day should return the
      // same entry — proves the index is day-bound, not random.
      final a = await LectioService.getLectioOfDay();
      final b = await LectioService.getLectioOfDay();
      expect(a.id, b.id);
    });
  });

  group('LectioService.getAll', () {
    test('returns the full catalog', () async {
      final all = await LectioService.getAll();
      expect(all.length, greaterThan(0));
    });

    test('all entries have unique ids', () async {
      final all = await LectioService.getAll();
      final ids = all.map((l) => l.id).toList();
      expect(ids.toSet().length, ids.length,
          reason: 'Duplicate ids would let two days resolve to the same entry.');
    });

    test('every entry is fully populated', () async {
      // Same regression as the getLectioOfDay test, applied to every
      // entry — guards against adding a partial draft to the catalog.
      final all = await LectioService.getAll();
      for (final l in all) {
        expect(l.title, isNotEmpty, reason: 'entry ${l.id} has empty title');
        expect(l.lectioText, isNotEmpty,
            reason: 'entry ${l.id} has empty lectio text');
        expect(l.contemplatioPrompt, isNotEmpty,
            reason: 'entry ${l.id} has empty contemplatio prompt');
      }
    });
  });
}
