import 'package:material_ui/material_ui.dart';
import 'package:buswatch_campus/models/report.dart';

/// Color associated with a report status.
Color statusColor(String status) {
  switch (status) {
    case ReportStatus.passage:
      return const Color(0xFF2E7D32);
    case ReportStatus.complet:
      return const Color(0xFF5E35B1);
    case ReportStatus.retard:
      return const Color(0xFFEF6C00);
    case ReportStatus.panne:
      return const Color(0xFFC62828);
    default:
      return const Color(0xFF616161);
  }
}

/// Icon associated with a report status.
IconData statusIcon(String status) {
  switch (status) {
    case ReportStatus.passage:
      return Icons.directions_bus;
    case ReportStatus.complet:
      return Icons.groups;
    case ReportStatus.retard:
      return Icons.schedule;
    case ReportStatus.panne:
      return Icons.build;
    default:
      return Icons.help_outline;
  }
}

/// Small rounded badge showing the status of a report.
class StatusChip extends StatelessWidget {
  final String status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon(status), size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            status,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}