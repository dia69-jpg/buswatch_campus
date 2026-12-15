import 'package:material_ui/material_ui.dart';
import 'package:buswatch_campus/data/bus_repository.dart';
import 'package:buswatch_campus/models/bus_line.dart';
import 'package:buswatch_campus/models/bus_stop.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:buswatch_campus/screens/add_report_screen.dart';
import 'package:buswatch_campus/services/eta_calculator.dart';
import 'package:buswatch_campus/utils/formatters.dart';
import 'package:buswatch_campus/widgets/bus_stop_timeline.dart';
import 'package:buswatch_campus/widgets/crowd_indicator.dart';
import 'package:buswatch_campus/widgets/empty_state.dart';
import 'package:buswatch_campus/widgets/status_chip.dart';

/// Line detail: ordered stops (timeline), latest report, status, crowd level
/// and estimated arrival times (ETA) for the upcoming stops.
class LineDetailScreen extends StatefulWidget {
  final BusLine line;
  final BusRepository repository;

  const LineDetailScreen({
    super.key,
    required this.line,
    required this.repository,
  });

  @override
  State<LineDetailScreen> createState() => _LineDetailScreenState();
}

class _LineDetailScreenState extends State<LineDetailScreen> {
  List<BusStop> _stops = [];
  Report? _report;
  List<StopEta> _etas = [];
  bool _loading = true;
  String? _error;

  /// A report older than this is still used, but flagged as unreliable.
  static const Duration _staleAfter = Duration(minutes: 60);

  @override
  void initState() {
    super.initState();
    _load(showLoader: false); // _loading is already true at first build
  }

  Future<void> _load({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final stops = await widget.repository.getStopsForLine(widget.line.id);
      final report =
      await widget.repository.getLatestReportForLine(widget.line.id);
      final etas = EtaCalculator.compute(
        stops: stops,
        reportedStopId: report?.stopId,
        reportTime: report?.createdAt,
        status: report?.status,
      );
      if (!mounted) return;
      setState(() {
        _stops = stops;
        _report = report;
        _etas = etas;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Impossible de charger les détails de la ligne.';
      });
    }
  }

  Future<void> _openAddReport() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddReportScreen(
          repository: widget.repository,
          initialLineId: widget.line.id,
        ),
      ),
    );
    if (saved == true && mounted) {
      _load(showLoader: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = colorFromHex(widget.line.colorHex);
    return Scaffold(
      appBar: AppBar(
        title: Text('Ligne ${widget.line.code}'),
        backgroundColor: color,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddReport,
        icon: const Icon(Icons.add_circle_outline),
        label: const Text('Signaler un bus'),
      ),
      body: _buildBody(color),
    );
  }

  Widget _buildBody(Color color) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return EmptyState(
        icon: Icons.cloud_off,
        title: 'Une erreur est survenue',
        message: _error!,
        actionLabel: 'Réessayer',
        onAction: _load,
      );
    }

    final report = _report;
    final stopName = report == null
        ? null
        : _stops.where((s) => s.id == report.stopId).firstOrNull?.name;
    final isStale = report != null &&
        DateTime.now().difference(report.createdAt) > _staleAfter;

    String unavailableText;
    if (report == null) {
      unavailableText = 'Pas de signalement : ETA indisponible';
    } else if (report.status == ReportStatus.panne) {
      unavailableText = 'Bus en panne : ETA indisponible';
    } else {
      unavailableText = 'ETA indisponible';
    }

    return RefreshIndicator(
      onRefresh: () => _load(showLoader: false),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          _LineHeader(
            line: widget.line,
            color: color,
            stopCount: _stops.length,
          ),
          const SizedBox(height: 16),
          if (report == null)
            const _NoReportCard()
          else
            _LastReportCard(
              report: report,
              stopName: stopName ?? 'Arrêt inconnu',
              color: color,
            ),
          if (isStale) ...[
            const SizedBox(height: 10),
            const _InfoBanner(
              icon: Icons.warning_amber_rounded,
              text: 'Ce signalement date de plus d\'une heure : '
                  'les heures estimées peuvent être peu fiables.',
            ),
          ],
          const SizedBox(height: 20),
          Text(
            'Arrêts et heures estimées',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (_etas.isEmpty)
            const EmptyState(
              icon: Icons.route,
              title: 'Aucun arrêt',
              message: 'Cette ligne n\'a pas encore d\'arrêts enregistrés.',
            )
          else
            Card(
              elevation: 0,
              margin: EdgeInsets.zero,
              color: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                child: BusStopTimeline(
                  items: _etas,
                  lineColor: color,
                  unavailableText: unavailableText,
                ),
              ),
            ),
          const SizedBox(height: 12),
          const _InfoBanner(
            icon: Icons.info_outline,
            text: 'Estimation basée sur les signalements des étudiants '
                '(heure du signalement + durées entre arrêts), '
                'pas sur un GPS.',
          ),
        ],
      ),
    );
  }
}

/// Line code, name and number of stops.
class _LineHeader extends StatelessWidget {
  final BusLine line;
  final Color color;
  final int stopCount;

  const _LineHeader({
    required this.line,
    required this.color,
    required this.stopCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 60,
          height: 60,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.directions_bus, color: Colors.white, size: 20),
              Text(
                line.code,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                line.name,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                '$stopCount arrêts',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Latest report of the line: stop, status, crowd level, time.
class _LastReportCard extends StatelessWidget {
  final Report report;
  final String stopName;
  final Color color;

  const _LastReportCard({
    required this.report,
    required this.stopName,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: color.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color.withValues(alpha: 0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.campaign, size: 18, color: color),
                const SizedBox(width: 6),
                Text(
                  'Dernier signalement',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '${formatHm(report.createdAt)} · ${timeAgo(report.createdAt)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.place, size: 20),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Vu à : $stopName',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 14,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusChip(status: report.status),
                CrowdIndicator(level: report.crowdLevel),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown when nobody has reported this line yet.
class _NoReportCard extends StatelessWidget {
  const _NoReportCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.campaign_outlined,
                size: 32, color: theme.colorScheme.outline),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Aucun signalement récent',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Soyez le premier à signaler un bus sur cette ligne.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small grey information banner.
class _InfoBanner extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoBanner({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}