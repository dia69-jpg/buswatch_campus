import 'package:buswatch_campus/models/bus_stop.dart';
import 'package:buswatch_campus/models/report.dart';

/// Display state of a stop relative to the last reported bus position.
enum StopProgress { passed, current, upcoming }

class StopEta {
  final BusStop stop;
  final StopProgress progress;

  /// Estimated arrival time. Null for passed stops, or when no ETA can be
  /// given (no report, or the bus is in PANNE).
  final DateTime? eta;

  const StopEta({required this.stop, required this.progress, this.eta});
}

class EtaCalculator {
  /// Computes the ETA of every stop of a line.
  ///
  /// The bus was seen at [reportedStopId] at [reportTime]; each following
  /// stop adds its `minsFromPrev` to the previous one
  /// (e.g. 08:10 + 6 = 08:16, + 8 = 08:24, + 4 = 08:28).
  ///
  /// [stops] may be in any order; they are sorted by `stopOrder`.
  /// Without a report, all stops are `upcoming` with no ETA.
  static List<StopEta> compute({
    required List<BusStop> stops,
    int? reportedStopId,
    DateTime? reportTime,
    String? status,
  }) {
    final sorted = [...stops]..sort((a, b) => a.stopOrder.compareTo(b.stopOrder));

    final reportedIndex = reportedStopId == null
        ? -1
        : sorted.indexWhere((s) => s.id == reportedStopId);

    if (reportedIndex == -1 || reportTime == null) {
      return sorted
          .map((s) => StopEta(stop: s, progress: StopProgress.upcoming))
          .toList();
    }

    // A broken-down bus has no reliable ETA.
    final canEstimate = status != ReportStatus.panne;

    final result = <StopEta>[];
    var time = reportTime;
    for (var i = 0; i < sorted.length; i++) {
      final stop = sorted[i];
      if (i < reportedIndex) {
        result.add(StopEta(stop: stop, progress: StopProgress.passed));
      } else if (i == reportedIndex) {
        result.add(StopEta(
          stop: stop,
          progress: StopProgress.current,
          eta: reportTime,
        ));
      } else {
        time = time.add(Duration(minutes: stop.minsFromPrev));
        result.add(StopEta(
          stop: stop,
          progress: StopProgress.upcoming,
          eta: canEstimate ? time : null,
        ));
      }
    }
    return result;
  }

  /// Formats as HH:mm (no `intl` dependency needed).
  static String formatHm(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}
