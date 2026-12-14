import 'package:flutter_test/flutter_test.dart';

import 'package:buswatch_campus/models/bus_stop.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:buswatch_campus/services/eta_calculator.dart';
import 'package:buswatch_campus/services/spam_guard.dart';

BusStop _s(int id, int order, int mins) => BusStop(
    id: id, lineId: 1, name: 'S$id', stopOrder: order, minsFromPrev: mins);

void main() {
  // Example from the cahier des charges (section 2.2).
  final stops = [_s(1, 1, 0), _s(2, 2, 5), _s(3, 3, 6), _s(4, 4, 8), _s(5, 5, 4)];
  final t = DateTime(2026, 12, 16, 8, 10);

  group('EtaCalculator', () {
    test('sums mins_from_prev: 08:16, 08:24, 08:28', () {
      final r = EtaCalculator.compute(
        stops: stops,
        reportedStopId: 2,
        reportTime: t,
        status: ReportStatus.passage,
      );
      expect(r[0].progress, StopProgress.passed);
      expect(r[1].progress, StopProgress.current);
      expect(EtaCalculator.formatHm(r[2].eta!), '08:16');
      expect(EtaCalculator.formatHm(r[3].eta!), '08:24');
      expect(EtaCalculator.formatHm(r[4].eta!), '08:28');
    });

    test('no report -> no ETA', () {
      final r = EtaCalculator.compute(stops: stops);
      expect(r.every((e) => e.eta == null), true);
    });

    test('PANNE -> no ETA for upcoming stops', () {
      final r = EtaCalculator.compute(
        stops: stops,
        reportedStopId: 2,
        reportTime: t,
        status: ReportStatus.panne,
      );
      expect(r[2].eta, isNull);
    });
  });

  group('SpamGuard', () {
    test('no previous report -> allowed', () {
      expect(SpamGuard.remainingFrom(null, t), isNull);
    });
    test('1 minute after -> 1 minute left', () {
      final left = SpamGuard.remainingFrom(t, t.add(const Duration(minutes: 1)));
      expect(left, const Duration(minutes: 1));
    });
    test('2 minutes after -> allowed', () {
      expect(SpamGuard.remainingFrom(t, t.add(const Duration(minutes: 2))), isNull);
    });
  });
}
