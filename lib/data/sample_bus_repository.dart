import 'package:buswatch_campus/data/bus_repository.dart';
import 'package:buswatch_campus/models/bus_line.dart';
import 'package:buswatch_campus/models/bus_stop.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:buswatch_campus/models/report_details.dart';

/// TEMPORARY in-memory data so the screens can run before SQLite exists.
/// Stage 4: replace this class by SqliteBusRepository in main.dart.
class SampleBusRepository implements BusRepository {
  static const List<BusLine> _lines = [
    BusLine(
        id: 1,
        code: 'L1',
        name: 'Gare - Centre-Ville - EST Nador',
        colorHex: '#1E88E5'),
    BusLine(
        id: 2,
        code: 'L2',
        name: 'Centre-Ville - Cité Universitaire',
        colorHex: '#43A047'),
    BusLine(
        id: 3,
        code: 'L3',
        name: 'Port - Faculté des Lettres',
        colorHex: '#F57C00'),
    BusLine(
        id: 4,
        code: 'L4',
        name: 'Marché - Campus Sud',
        colorHex: '#8E24AA'),
  ];

  // (stop name, minutes from previous stop) for each line.
  static const Map<int, List<(String, int)>> _stopData = {
    1: [
      ('Gare Routière', 0),
      ('Centre-Ville', 5),
      ('Bibliothèque', 6),
      ('Cité Universitaire', 8),
      ('Faculté des Sciences', 4),
    ],
    2: [
      ('Centre-Ville', 0),
      ('Hôpital', 4),
      ('Place du Marché', 5),
      ('Résidence Al Amal', 7),
      ('Cité Universitaire', 6),
    ],
    3: [
      ('Port', 0),
      ('Corniche', 6),
      ('Poste Centrale', 5),
      ('Lycée Ibn Sina', 4),
      ('Faculté des Lettres', 7),
      ('EST Nador', 5),
    ],
    4: [
      ('Marché', 0),
      ('Stade Municipal', 5),
      ('Tribunal', 4),
      ('Gare Routière', 6),
      ('Résidence Universitaire', 5),
      ('Restaurant Universitaire', 3),
      ('Campus Sud', 4),
    ],
  };

  late final List<BusStop> _stops = _buildStops();
  late final List<Report> _reports = _buildReports();

  List<BusStop> _buildStops() {
    final result = <BusStop>[];
    var nextId = 1;
    _stopData.forEach((lineId, entries) {
      for (var i = 0; i < entries.length; i++) {
        result.add(BusStop(
          id: nextId++,
          lineId: lineId,
          name: entries[i].$1,
          stopOrder: i + 1,
          minsFromPrev: entries[i].$2,
        ));
      }
    });
    return result;
  }

  BusStop _stopAt(int lineId, int order) {
    return _stops
        .firstWhere((s) => s.lineId == lineId && s.stopOrder == order);
  }

  List<Report> _buildReports() {
    final now = DateTime.now();
    return [
      Report(
        id: 1,
        lineId: 1,
        stopId: _stopAt(1, 2).id,
        status: ReportStatus.passage,
        crowdLevel: 2,
        createdAt: now.subtract(const Duration(minutes: 3)),
      ),
      Report(
        id: 2,
        lineId: 2,
        stopId: _stopAt(2, 3).id,
        status: ReportStatus.retard,
        crowdLevel: 1,
        createdAt: now.subtract(const Duration(minutes: 9)),
      ),
      Report(
        id: 3,
        lineId: 3,
        stopId: _stopAt(3, 2).id,
        status: ReportStatus.complet,
        crowdLevel: 3,
        createdAt: now.subtract(const Duration(minutes: 15)),
      ),
      // Line 4 has no report on purpose: it tests the "no report" state.
    ];
  }

  @override
  Future<List<BusLine>> getLines() async {
    final lines = List<BusLine>.from(_lines);
    lines.sort((a, b) => a.code.compareTo(b.code));
    return lines;
  }

  @override
  Future<List<BusLine>> searchLines(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return getLines();
    return _lines.where((line) {
      if (line.code.toLowerCase().contains(q)) return true;
      if (line.name.toLowerCase().contains(q)) return true;
      return _stops.any(
            (s) => s.lineId == line.id && s.name.toLowerCase().contains(q),
      );
    }).toList();
  }

  @override
  Future<List<BusStop>> getStopsForLine(int lineId) async {
    final stops = _stops.where((s) => s.lineId == lineId).toList();
    stops.sort((a, b) => a.stopOrder.compareTo(b.stopOrder));
    return stops;
  }

  @override
  Future<Report?> getLatestReportForLine(int lineId) async {
    final reports = _reports.where((r) => r.lineId == lineId).toList();
    if (reports.isEmpty) return null;
    reports.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return reports.first;
  }

  @override
  Future<List<ReportDetails>> getLatestReports({int limit = 5}) async {
    final reports = List<Report>.from(_reports);
    reports.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return reports.take(limit).map((r) {
      final line = _lines.firstWhere((l) => l.id == r.lineId);
      final stop = _stops.firstWhere((s) => s.id == r.stopId);
      return ReportDetails(
        report: r,
        lineCode: line.code,
        lineName: line.name,
        lineColorHex: line.colorHex,
        stopName: stop.name,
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
    var nextId = 1;
    for (final r in _reports) {
      if (r.id >= nextId) nextId = r.id + 1;
    }
    _reports.add(Report(
      id: nextId,
      lineId: lineId,
      stopId: stopId,
      status: status,
      crowdLevel: crowdLevel,
      createdAt: createdAt,
    ));
    return nextId;
  }
}