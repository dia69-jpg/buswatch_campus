import 'package:material_ui/material_ui.dart';
import 'package:buswatch_campus/data/bus_repository.dart';
import 'package:buswatch_campus/data/demo_seeder.dart';
import 'package:buswatch_campus/data/sqlite_bus_repository.dart';
import 'package:buswatch_campus/screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Opens the SQLite database and inserts the demo data (4 lines, stops and
  // 3 reports) only if the tables are empty.
  await DemoSeeder.seedIfEmpty();
  runApp(const BusWatchApp());
}

class BusWatchApp extends StatelessWidget {
  const BusWatchApp({super.key});

  // Real local database (SQLite).
  static final BusRepository _repository = SqliteBusRepository();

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