import 'package:buswatch_campus/data/bus_repository.dart';

/// Anti-spam: blocks a new report on a line for [cooldown] after the
/// previous report on that same line.
class SpamGuard {
  static const Duration cooldown = Duration(minutes: 2);

  final BusRepository _repository;
  final DateTime Function() _now;

  SpamGuard(this._repository, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  /// Time left before a new report is allowed on [lineId],
  /// or null if the user can report now.
  Future<Duration?> remainingCooldown(int lineId) async {
    final last = await _repository.getLatestReportForLine(lineId);
    return remainingFrom(last?.createdAt, _now());
  }

  Future<bool> canReport(int lineId) async =>
      (await remainingCooldown(lineId)) == null;

  /// Pure helper (easy to unit-test).
  static Duration? remainingFrom(DateTime? lastReportAt, DateTime now) {
    if (lastReportAt == null) return null;
    final remaining = cooldown - now.difference(lastReportAt);
    return remaining > Duration.zero ? remaining : null;
  }
}
