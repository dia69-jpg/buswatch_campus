import 'package:material_ui/material_ui.dart';
import 'package:buswatch_campus/data/bus_repository.dart';
import 'package:buswatch_campus/models/bus_line.dart';

/// TEMPORARY placeholder. The full screen (stops timeline + ETA) comes next.
class LineDetailScreen extends StatelessWidget {
  final BusLine line;
  final BusRepository repository;

  const LineDetailScreen({
    super.key,
    required this.line,
    required this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Ligne ${line.code}')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            '${line.name}\n\nDétails de la ligne: bientôt',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}