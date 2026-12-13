import 'package:flutter/material.dart';
import '../services/api.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'add_property_screen.dart';
import 'property_details_screen.dart';

class MyPropertiesScreen extends StatefulWidget {
  const MyPropertiesScreen({super.key});
  @override
  State<MyPropertiesScreen> createState() => _MyPropertiesScreenState();
}

class _MyPropertiesScreenState extends State<MyPropertiesScreen> {
  late Future<List<Map<String, dynamic>>> _future = _fetch();
  Future<List<Map<String, dynamic>>> _fetch() => Api.list('/properties', q: {'mine': 'true'});
  Future<void> _reload() {
    setState(() { _future = _fetch(); });
    return _future.then((_) {}, onError: (_) {});
  }

  Future<void> _open(Map<String, dynamic>? p) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => AddPropertyScreen(existing: p)));
    _reload();
  }

  Future<void> _toggleRented(Map<String, dynamic> p) async {
    final nowAvailable = p['available'] == false; // loué -> disponible, et inversement
    try {
      await Api.put('/properties/${p['id']}', {'available': nowAvailable});
      if (mounted) snack(context, nowAvailable ? 'Annonce marquée comme disponible' : 'Annonce marquée comme louée');
      _reload();
    } catch (e) {
      if (mounted) snack(context, Api.message(e));
    }
  }

  Future<void> _delete(Map<String, dynamic> p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Supprimer l’annonce ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await Api.delete('/properties/${p['id']}');
      _reload();
    } catch (e) {
      if (mounted) snack(context, Api.message(e));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Mes annonces', style: TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            CircleAvatar(backgroundColor: kBlue, child: IconButton(icon: const Icon(Icons.add, color: Colors.white), onPressed: () => _open(null))),
            const SizedBox(width: 12),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: _reload,
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _future,
            builder: (c, s) {
              if (s.connectionState != ConnectionState.done) return const Skeleton(count: 3);
              if (s.hasError) return ListView(children: [EmptyState(Icons.wifi_off, 'Connexion impossible', subtitle: Api.message(s.error!))]);
              if (s.data!.isEmpty) {
                return ListView(children: const [
                  SizedBox(height: 80),
                  EmptyState(Icons.home_work_outlined, 'Aucune annonce', subtitle: 'Appuyez sur + pour publier votre premier logement.'),
                ]);
              }
              return ListView(
                children: s.data!.map((p) {
                  final rented = p['available'] == false;
                  return PropertyCard(
                    p: p,
                    onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => PropertyDetailsScreen(id: p['id'] as int))),
                    actions: [
                      Column(children: [
                        IconButton(icon: const Icon(Icons.edit, color: kLight), onPressed: () => _open(p)),
                        IconButton(
                            tooltip: rented ? 'Marquer comme disponible' : 'Marquer comme loué',
                            icon: Icon(rented ? Icons.lock_open : Icons.key, color: rented ? Colors.green : Colors.orange),
                            onPressed: () => _toggleRented(p)),
                        IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => _delete(p)),
                      ]),
                    ],
                  );
                }).toList(),
              );
            },
          ),
        ),
      );
}
