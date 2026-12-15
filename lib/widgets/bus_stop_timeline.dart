import 'package:material_ui/material_ui.dart';
import 'package:buswatch_campus/services/eta_calculator.dart';

/// Vertical route timeline: passed stops, current bus position, upcoming
/// stops with their estimated arrival time (ETA).
class BusStopTimeline extends StatelessWidget {
  final List<StopEta> items;
  final Color lineColor;

  /// Text shown for upcoming stops that have no ETA
  /// (no report yet, or bus broken down).
  final String unavailableText;

  const BusStopTimeline({
    super.key,
    required this.items,
    required this.lineColor,
    required this.unavailableText,
  });

  @override
  Widget build(BuildContext context) {
    final nextIndex = items.indexWhere(
          (e) => e.progress == StopProgress.upcoming && e.eta != null,
    );
    return Column(
      children: [
        for (var i = 0; i < items.length; i++)
          _TimelineRow(
            item: items[i],
            isFirst: i == 0,
            isLast: i == items.length - 1,
            isNext: i == nextIndex,
            lineColor: lineColor,
            unavailableText: unavailableText,
          ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final StopEta item;
  final bool isFirst;
  final bool isLast;
  final bool isNext;
  final Color lineColor;
  final String unavailableText;

  const _TimelineRow({
    required this.item,
    required this.isFirst,
    required this.isLast,
    required this.isNext,
    required this.lineColor,
    required this.unavailableText,
  });

  static const Color _grey = Color(0xFF9E9E9E);
  static const Color _track = Color(0xFFD0D5DD);

  Widget _marker() {
    switch (item.progress) {
      case StopProgress.passed:
        return Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            color: _grey,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, size: 15, color: Colors.white),
        );
      case StopProgress.current:
        return Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: lineColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: lineColor.withValues(alpha: 0.4),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Icon(Icons.directions_bus,
              size: 18, color: Colors.white),
        );
      case StopProgress.upcoming:
        return Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: lineColor, width: 3),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stop = item.stop;
    final passed = item.progress == StopProgress.passed;
    final current = item.progress == StopProgress.current;
    final eta = item.eta;

    final topColor = (passed || current) ? lineColor : _track;
    final bottomColor = passed ? lineColor : _track;

    String subtitle;
    if (passed) {
      subtitle = 'Déjà passé';
    } else if (current) {
      subtitle = 'Bus signalé ici';
    } else if (eta != null) {
      subtitle = "+${stop.minsFromPrev} min depuis l'arrêt précédent";
    } else {
      subtitle = unavailableText;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Container(
                  width: 3,
                  height: 12,
                  color: isFirst ? Colors.transparent : topColor,
                ),
                _marker(),
                Expanded(
                  child: Container(
                    width: 3,
                    color: isLast ? Colors.transparent : bottomColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          stop.name,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight:
                            passed ? FontWeight.w500 : FontWeight.bold,
                            color: passed ? _grey : null,
                          ),
                        ),
                      ),
                      if (isNext) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: lineColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Prochain',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: lineColor,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (eta != null)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Align(
                alignment: Alignment.centerRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      EtaCalculator.formatHm(eta),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: current ? lineColor : null,
                      ),
                    ),
                    Text(
                      current ? 'Signalé' : 'ETA',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
