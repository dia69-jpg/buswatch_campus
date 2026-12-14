import 'package:buswatch_campus/models/report.dart';

/// A report together with the info needed to display it in the
/// "Latest Reports" list (line code/name/color and stop name).
class ReportDetails {
  final Report report;
  final String lineCode;
  final String lineName;
  final String lineColorHex;
  final String stopName;

  const ReportDetails({
    required this.report,
    required this.lineCode,
    required this.lineName,
    required this.lineColorHex,
    required this.stopName,
  });
}
