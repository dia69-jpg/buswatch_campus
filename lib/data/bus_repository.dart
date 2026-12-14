import 'package:buswatch_campus/models/bus_line.dart';
import 'package:buswatch_campus/models/bus_stop.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:buswatch_campus/models/report_details.dart';

/// Contract between the UI (home / line detail screens) and the data layer.
/// The SQLite teammate must implement this class using DbHelper.
abstract class BusRepository {
  /// All bus lines, ordered by code.
  Future<List<BusLine>> getLines();

  /// Lines whose code, name or one of whose stop names contains [query]
  /// (case-insensitive). An empty query returns all lines.
  Future<List<BusLine>> searchLines(String query);

  /// Stops of a line, ordered by stop_order ascending.
  Future<List<BusStop>> getStopsForLine(int lineId);

  /// The most recent report of a line, or null if there is none.
  Future<Report?> getLatestReportForLine(int lineId);

  /// The most recent reports (all lines), newest first.
  Future<List<ReportDetails>> getLatestReports({int limit = 5});

  /// Saves a new report and returns its generated id.
  /// [createdAt] should come from `DateTime.now()` (stored as ISO-8601).
  Future<int> insertReport({
    required int lineId,
    required int stopId,
    required String status,
    required int crowdLevel,
    required DateTime createdAt,
  });
}
