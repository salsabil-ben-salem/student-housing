import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../services/api.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'map_screen.dart';
import 'property_details_screen.dart';
import 'search_screen.dart';
import 'shell.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic> _filters = {};
  late Future<List<Map<String, dynamic>>> _future = _fetch();
  final _kw = TextEditingController();
  bool _showAll = false;

  /// Filtres serveur (ville, prix...) puis filtre distance + tri côté app.
  Future<List<Map<String, dynamic>>> _fetch() async {
    final server = Map<String, dynamic>.from(_filters)
      ..remove('sort')
      ..remove('near_uni')
      ..remove('near_km');
    var list = await Api.list('/properties', q: server);
    final uni = _filters['near_uni'] as String?;
    final km = _filters['near_km'] as num?;
    final center = uni == null ? null : kUniCoords[uni];
    double dist(Map<String, dynamic> p) =>
        const Distance().as(LengthUnit.Kilometer, center!, propertyPoint(p));
    if (center != null && km != null) list = list.where((p) => dist(p) <= km).toList();
    switch (_filters['sort']) {
      case 'price_asc':
        list.sort((a, b) => (a['price'] as num).compareTo(b['price'] as num));
      case 'price_desc':
        list.sort((a, b) => (b['price'] as num).compareTo(a['price'] as num));
      case 'distance':
        if (center != null) list.sort((a, b) => dist(a).compareTo(dist(b)));
    }
    return list;
  }

  Future<void> _reload() {
    setState(() { _future = _fetch(); });
    return _future.then((_) {}, onError: (_) {});
  }

  void _open(Map<String, dynamic> p) => Navigator.push(
      context, MaterialPageRoute(builder: (_) => PropertyDetailsScreen(id: p['id'] as int)));

  Future<void> _openSearch() async {
    final f = await Navigator.push<Map<String, dynamic>>(
        context, MaterialPageRoute(builder: (_) => SearchScreen(initial: _filters)));
    if (f != null) {
      _filters = f;
      _kw.text = (f['q'] ?? '').toString();
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final student = Api.role == 'STUDENT';
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kBlue,
        foregroundColor: Colors.white,
        title: const Row(children: [Icon(Icons.apartment_rounded), SizedBox(width: 8), Text('Student Housing')]),
        titleTextStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
        actions: [
          IconButton(
              tooltip: 'Carte des logements',
              icon: const Icon(Icons.map_outlined),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MapScreen()))),
          ValueListenableBuilder<int>(
            valueListenable: Api.unread,
            builder: (_, n, __) => IconButton(
              tooltip: 'Messages',
              icon: Badge(label: Text('$n'), isLabelVisible: n > 0, child: const Icon(Icons.notifications_none)),
              onPressed: () => tabIndex.value = 2,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: ListView(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Bonjour 👋', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const Text('Trouvez votre logement idéal'),
              const SizedBox(height: 12),
              TextField(
                controller: _kw,
                textInputAction: TextInputAction.search,
                onSubmitted: (v) {
                  _filters = {..._filters, if (v.trim().isNotEmpty) 'q': v.trim()};
                  if (v.trim().isEmpty) _filters.remove('q');
                  _reload();
                },
                decoration: InputDecoration(
                    hintText: 'Rechercher un logement...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(icon: const Icon(Icons.tune), onPressed: _openSearch)),
              ),
            ]),
          ),
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
                gradient: const LinearGradient(
                    begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [kBlue, kLight]),
                borderRadius: BorderRadius.circular(20)),
            child: Stack(children: [
              Positioned(
                  right: -8,
                  bottom: -16,
                  child: Icon(Icons.apartment_rounded, size: 120, color: Colors.white.withValues(alpha: 0.2))),
              SizedBox(
                width: double.infinity,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  const Text('Votre logement\nà portée de main',
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 14),
                  FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: kBlue),
                      onPressed: _openSearch,
                      child: const Text('Découvrir →')),
                ]),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Logements récents', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              TextButton(
                  onPressed: () => setState(() => _showAll = !_showAll),
                  child: Text(_showAll ? 'Réduire' : 'Voir tout →')),
            ]),
          ),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _future,
            builder: (c, s) {
              if (s.connectionState != ConnectionState.done) {
                return _showAll ? const Skeleton(count: 3) : const Skeleton(horizontal: true, count: 3);
              }
              if (s.hasError) {
                return Padding(
                    padding: const EdgeInsets.all(24),
                    child: EmptyState(Icons.wifi_off, 'Connexion impossible', subtitle: Api.message(s.error!)));
              }
              final list = s.data!;
              if (list.isEmpty) {
                return const Padding(
                    padding: EdgeInsets.all(16),
                    child: EmptyState(Icons.search_off, 'Aucun logement trouvé',
                        subtitle: 'Essayez d’autres filtres.'));
              }
              if (_showAll) {
                return Column(
                  children: list
                      .map((p) => PropertyCard(
                            p: p,
                            onTap: () => _open(p),
                            actions: [if (student) FavButton(p['id'] as int)],
                          ))
                      .toList(),
                );
              }
              return SizedBox(
                height: 236,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
                  itemCount: list.length > 10 ? 10 : list.length,
                  itemBuilder: (_, i) => PropertyTile(p: list[i], onTap: () => _open(list[i]), showFav: student),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }
}
