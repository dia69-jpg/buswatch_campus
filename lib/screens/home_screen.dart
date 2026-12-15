import 'package:material_ui/material_ui.dart';
import 'package:buswatch_campus/data/bus_repository.dart';
import 'package:buswatch_campus/models/bus_line.dart';
import 'package:buswatch_campus/models/report_details.dart';
import 'package:buswatch_campus/screens/add_report_screen.dart';
import 'package:buswatch_campus/screens/line_detail_screen.dart';
import 'package:buswatch_campus/widgets/bus_line_card.dart';
import 'package:buswatch_campus/widgets/empty_state.dart';
import 'package:buswatch_campus/widgets/report_card.dart';
import 'package:buswatch_campus/widgets/search_bar_widget.dart';

/// Home screen: header, search, bus lines and latest reports.
class HomeScreen extends StatefulWidget {
  final BusRepository repository;

  const HomeScreen({super.key, required this.repository});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<BusLine> _lines = [];
  List<ReportDetails> _reports = [];
  bool _loading = true;
  String? _error;
  String _query = '';
  int _requestId = 0; // protects against out-of-order async results

  @override
  void initState() {
    super.initState();
    _load(showLoader: false); // _loading is already true at first build
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load({bool showLoader = true}) async {
    final requestId = ++_requestId;
    if (showLoader) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final lines = await widget.repository.searchLines(_query);
      final reports = await widget.repository.getLatestReports(limit: 5);
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _lines = lines;
        _reports = reports;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _loading = false;
        _error = 'Impossible de charger les données.';
      });
    }
  }

  void _onSearchChanged(String value) {
    _query = value.trim();
    _load(showLoader: false);
  }

  void _clearSearch() {
    _searchController.clear();
    _onSearchChanged('');
  }

  void _openLine(BusLine line) {
    FocusScope.of(context).unfocus();
    Navigator.of(context)
        .push(
      MaterialPageRoute<void>(
        builder: (_) => LineDetailScreen(
          line: line,
          repository: widget.repository,
        ),
      ),
    )
        .then((_) {
      // A new report may have been added: refresh when coming back.
      if (mounted) _load(showLoader: false);
    });
  }

  Future<void> _openAddReport() async {
    FocusScope.of(context).unfocus();
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddReportScreen(repository: widget.repository),
      ),
    );
    if (saved == true && mounted) {
      _load(showLoader: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddReport,
        icon: const Icon(Icons.add_circle_outline),
        label: const Text('Signaler un bus'),
      ),
      body: Column(
        children: [
          _HomeHeader(
            controller: _searchController,
            onChanged: _onSearchChanged,
            onClear: _clearSearch,
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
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

    final searching = _query.isNotEmpty;

    return RefreshIndicator(
      onRefresh: () => _load(showLoader: false),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _SectionTitle(
              icon: Icons.directions_bus_outlined,
              title: 'Lignes de bus',
              count: _lines.length,
            ),
          ),
          if (_lines.isEmpty)
            SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.search_off,
                title: searching ? 'Aucun résultat' : 'Aucune ligne disponible',
                message: searching
                    ? 'Aucune ligne ou arrêt ne correspond à « $_query ».'
                    : 'Les lignes de bus apparaîtront ici.',
                actionLabel: searching ? 'Effacer la recherche' : null,
                onAction: searching ? _clearSearch : null,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.separated(
                itemCount: _lines.length,
                itemBuilder: (context, index) {
                  final line = _lines[index];
                  return BusLineCard(
                    line: line,
                    onTap: () => _openLine(line),
                  );
                },
                separatorBuilder: (context, index) =>
                const SizedBox(height: 10),
              ),
            ),
          if (!searching) ...[
            SliverToBoxAdapter(
              child: _SectionTitle(
                icon: Icons.history,
                title: 'Derniers signalements',
                count: _reports.length,
              ),
            ),
            if (_reports.isEmpty)
              const SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.campaign_outlined,
                  title: 'Aucun signalement',
                  message: 'Les signalements des étudiants apparaîtront ici.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.separated(
                  itemCount: _reports.length,
                  itemBuilder: (context, index) {
                    final details = _reports[index];
                    return ReportCard(
                      details: details,
                      onTap: () => _openLine(
                        BusLine(
                          id: details.report.lineId,
                          code: details.lineCode,
                          name: details.lineName,
                          colorHex: details.lineColorHex,
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (context, index) =>
                  const SizedBox(height: 10),
                ),
              ),
          ],
          // Extra space so the floating button never hides the last card.
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
    );
  }
}

/// Blue/teal header with the app branding and the search bar.
class _HomeHeader extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _HomeHeader({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1565C0), Color(0xFF26A69A)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.directions_bus,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'BusWatch Campus',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Suivi collaboratif des bus universitaires',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SearchBarWidget(
                controller: controller,
                onChanged: onChanged,
                onClear: onClear,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Section title with an icon and a small counter badge.
class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final int count;

  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            title,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}