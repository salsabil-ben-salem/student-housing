import 'package:flutter/material.dart';
import '../services/api.dart';
import '../widgets/common.dart';
import 'property_details_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late Future<List<Map<String, dynamic>>> _future = Api.list('/favorites');

  Future<void> _reload() {
    setState(() { _future = Api.list('/favorites'); });
    return _future.then((_) {}, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('♥ Mes favoris')),
        body: RefreshIndicator(
          onRefresh: _reload,
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _future,
            builder: (c, s) {
              if (s.connectionState != ConnectionState.done) return const Skeleton(count: 4);
              if (s.hasError) return ListView(children: [EmptyState(Icons.wifi_off, 'Connexion impossible', subtitle: Api.message(s.error!))]);
              if (s.data!.isEmpty) {
                return ListView(children: const [
                  SizedBox(height: 80),
                  EmptyState(Icons.favorite_border, 'Aucun favori',
                      subtitle: 'Appuyez sur ❤️ sur un logement pour le retrouver ici.'),
                ]);
              }
              return ListView(
                children: s.data!
                    .map((p) => PropertyCard(
                          p: p,
                          onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => PropertyDetailsScreen(id: p['id'] as int))),
                          actions: [
                            IconButton(
                              icon: const Icon(Icons.favorite, color: Colors.red),
                              onPressed: () async {
                                try {
                                  await Api.toggleFavorite(p['id'] as int);
                                  _reload();
                                } catch (e) {
                                  if (c.mounted) snack(c, Api.message(e));
                                }
                              },
                            ),
                          ],
                        ))
                    .toList(),
              );
            },
          ),
        ),
      );
}
