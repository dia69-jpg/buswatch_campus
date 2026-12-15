import 'package:material_ui/material_ui.dart';
import 'package:buswatch_campus/data/bus_repository.dart';
import 'package:buswatch_campus/data/sample_bus_repository.dart';
import 'package:buswatch_campus/screens/home_screen.dart';

void main() {
  runApp(const BusWatchApp());
}

class BusWatchApp extends StatelessWidget {
  const BusWatchApp({super.key});

  // TEMPORARY: sample data. Stage 4 replaces this by SqliteBusRepository.
  static final BusRepository _repository = SampleBusRepository();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BusWatch Campus',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        scaffoldBackgroundColor: const Color(0xFFF4F6FB),
      ),
      home: HomeScreen(repository: _repository),
    );
  }
}