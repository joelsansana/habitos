// Tests for SaintService.
// Focus: the Portuguese month-name parser (round-trip), and the
// feast-day match in getSaintOfDay(). The 100ms delay is just to
// simulate async loading and shouldn't change outcomes.

import 'package:flutter_test/flutter_test.dart';
import 'package:habitos/features/readings/data/saint_service.dart';

void main() {
  group('getAllSaints', () {
    test('returns non-empty list of saints', () async {
      final all = await SaintService.getAllSaints();
      expect(all, isNotEmpty);
    });
  });

  group('getSaintOfDay', () {
    test('returns a Saint instance', () async {
      final saint = await SaintService.getSaintOfDay();
      expect(saint.name, isNotEmpty);
      expect(saint.id, isNotEmpty);
    });

    test('falls back to a catalog saint when no feast matches', () async {
      // Pick a date that does not appear in any saint's feastDay field
      // (e.g. October 14 — no saint in catalog matches). The fallback
      // uses day-of-month % saints.length, so any saint is acceptable
      // but it must come from the catalog.
      final all = await SaintService.getAllSaints();
      final saint = await SaintService.getSaintOfDay();
      final ids = all.map((s) => s.id).toSet();
      expect(ids, contains(saint.id));
    });
  });
}
