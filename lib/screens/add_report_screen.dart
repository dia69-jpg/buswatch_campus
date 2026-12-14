import 'package:material_ui/material_ui.dart';

import 'package:buswatch_campus/data/bus_repository.dart';
import 'package:buswatch_campus/models/bus_line.dart';
import 'package:buswatch_campus/models/bus_stop.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:buswatch_campus/services/spam_guard.dart';

/// Quick report form: line, stop, status, crowd level (1-3).
/// Pops with `true` when a report was saved, so the caller can refresh.
class AddReportScreen extends StatefulWidget {
  final BusRepository repository;

  /// Optional: pre-select a line (e.g. when opened from the line detail).
  final int? initialLineId;

  const AddReportScreen({
    super.key,
    required this.repository,
    this.initialLineId,
  });

  @override
  State<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends State<AddReportScreen> {
  late final SpamGuard _spamGuard = SpamGuard(widget.repository);

  List<BusLine> _lines = [];
  List<BusStop> _stops = [];
  int? _lineId;
  int? _stopId;
  String _status = ReportStatus.passage;
  int _crowd = 1;

  bool _loading = true;
  bool _submitting = false;

  static const _statusLabels = {
    ReportStatus.passage: 'Passage',
    ReportStatus.complet: 'Complet',
    ReportStatus.retard: 'Retard',
    ReportStatus.panne: 'Panne',
  };
  static const _crowdLabels = {1: '1 · Faible', 2: '2 · Moyen', 3: '3 · Élevé'};

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final lines = await widget.repository.getLines();
    if (!mounted) return;
    setState(() {
      _lines = lines;
      _loading = false;
    });
    final initial = widget.initialLineId;
    if (initial != null && lines.any((l) => l.id == initial)) {
      await _selectLine(initial);
    }
  }

  Future<void> _selectLine(int? lineId) async {
    setState(() {
      _lineId = lineId;
      _stopId = null;
      _stops = [];
    });
    if (lineId == null) return;
    final stops = await widget.repository.getStopsForLine(lineId);
    if (!mounted || _lineId != lineId) return;
    setState(() => _stops = stops);
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    final lineId = _lineId;
    final stopId = _stopId;
    if (lineId == null || stopId == null) {
      _snack('Choisissez une ligne et un arrêt.');
      return;
    }

    setState(() => _submitting = true);
    try {
      final remaining = await _spamGuard.remainingCooldown(lineId);
      if (remaining != null) {
        final secs = remaining.inSeconds + 1;
        _snack('Un signalement a déjà été envoyé sur cette ligne. '
            'Réessayez dans ${secs ~/ 60}m ${(secs % 60).toString().padLeft(2, '0')}s.');
        return;
      }

      await widget.repository.insertReport(
        lineId: lineId,
        stopId: stopId,
        status: _status,
        crowdLevel: _crowd,
        createdAt: DateTime.now(),
      );
      if (!mounted) return;
      _snack('Signalement enregistré. Merci !');
      Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) _snack('Erreur : impossible d\'enregistrer le signalement.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Signaler un bus')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButtonFormField<int>(
                  initialValue: _lineId,
                  decoration: const InputDecoration(
                    labelText: 'Ligne',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final l in _lines)
                      DropdownMenuItem(
                        value: l.id,
                        child: Text('${l.code} — ${l.name}',
                            overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: _selectLine,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  key: ValueKey('stops-$_lineId'),
                  initialValue: _stopId,
                  decoration: const InputDecoration(
                    labelText: 'Arrêt',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final s in _stops)
                      DropdownMenuItem(
                        value: s.id,
                        child: Text('${s.stopOrder}. ${s.name}',
                            overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged:
                      _lineId == null ? null : (v) => setState(() => _stopId = v),
                ),
                const SizedBox(height: 24),
                Text('État du bus',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final s in ReportStatus.all)
                      ChoiceChip(
                        label: Text(_statusLabels[s] ?? s),
                        selected: _status == s,
                        onSelected: (_) => setState(() => _status = s),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                Text('Affluence',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final level in [1, 2, 3])
                      ChoiceChip(
                        label: Text(_crowdLabels[level]!),
                        selected: _crowd == level,
                        onSelected: (_) => setState(() => _crowd = level),
                      ),
                  ],
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: _submitting ? null : _submit,
                  icon: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                  label: const Text('Envoyer le signalement'),
                ),
              ],
            ),
    );
  }
}
