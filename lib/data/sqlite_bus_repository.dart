import 'package:buswatch_campus/data/bus_repository.dart';
import 'package:buswatch_campus/data/db_helper.dart';
import 'package:buswatch_campus/models/bus_line.dart';
import 'package:buswatch_campus/models/bus_stop.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:buswatch_campus/models/report_details.dart';

class SqliteBusRepository implements BusRepository {
  final DbHelper _dbHelper;

  SqliteBusRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  @override
  Future<List<BusLine>> getLines() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'bus_lines',
      orderBy: 'code ASC',
    );
    return maps.map((map) => BusLine.fromMap(map)).toList();
  }

  @override
  Future<List<BusLine>> searchLines(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return getLines();
    }

    final db = await _dbHelper.database;
    final pattern = '%$trimmed%';

    final maps = await db.rawQuery('''
      SELECT DISTINCT bl.*
      FROM bus_lines bl
      LEFT JOIN bus_stops bs ON bl.id = bs.line_id
      WHERE bl.code LIKE ? COLLATE NOCASE
         OR bl.name LIKE ? COLLATE NOCASE
         OR bs.name LIKE ? COLLATE NOCASE
      ORDER BY bl.code ASC
    ''', [pattern, pattern, pattern]);

    return maps.map((map) => BusLine.fromMap(map)).toList();
  }

  @override
  Future<List<BusStop>> getStopsForLine(int lineId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'bus_stops',
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'stop_order ASC',
    );
    return maps.map((map) => BusStop.fromMap(map)).toList();
  }

  @override
  Future<Report?> getLatestReportForLine(int lineId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'reports',
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'created_at DESC, id DESC',
      limit: 1,
    );

    if (maps.isEmpty) {
      return null;
    }
    return Report.fromMap(maps.first);
  }

  @override
  Future<List<ReportDetails>> getLatestReports({int limit = 5}) async {
    final db = await _dbHelper.database;
    final maps = await db.rawQuery('''
      SELECT
        r.id,
        r.line_id,
        r.stop_id,
        r.status,
        r.crowd_level,
        r.created_at,
        bl.code AS line_code,
        bl.name AS line_name,
        bl.color_hex AS line_color_hex,
        bs.name AS stop_name
      FROM reports r
      INNER JOIN bus_lines bl ON r.line_id = bl.id
      INNER JOIN bus_stops bs ON r.stop_id = bs.id
      ORDER BY r.created_at DESC, r.id DESC
      LIMIT ?
    ''', [limit]);

    return maps.map((map) {
      final report = Report.fromMap(map);
      return ReportDetails(
        report: report,
        lineCode: map['line_code'] as String,
        lineName: map['line_name'] as String,
        lineColorHex: map['line_color_hex'] as String,
        stopName: map['stop_name'] as String,
      );
    }).toList();
  }

  @override
  Future<int> insertReport({
    required int lineId,
    required int stopId,
    required String status,
    required int crowdLevel,
    required DateTime createdAt,
  }) async {
    if (!ReportStatus.all.contains(status)) {
      throw ArgumentError.value(status, 'status', 'Invalid report status');
    }
    if (crowdLevel < 1 || crowdLevel > 3) {
      throw ArgumentError.value(crowdLevel, 'crowdLevel', 'Must be 1..3');
    }

    final db = await _dbHelper.database;
    return db.insert('reports', {
      'line_id': lineId,
      'stop_id': stopId,
      'status': status,
      'crowd_level': crowdLevel,
      'created_at': createdAt.toIso8601String(),
    });
  }
}
