import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/api.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'property_details_screen.dart';

/// Carte OpenStreetMap (gratuit, sans clé API) avec un pin par annonce.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final Future<List<Map<String, dynamic>>> _future = Api.list('/properties');
  Map<String, dynamic>? _selected;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Carte des logements')),
        body: FutureBuilder<List<Map<String, dynamic>>>(
          future: _future,
          builder: (c, s) {
            if (s.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
            if (s.hasError) return EmptyState(Icons.wifi_off, 'Connexion impossible', subtitle: Api.message(s.error!));
            final list = s.data!;
            final center = list.isEmpty ? const LatLng(34.0, 9.5) : propertyPoint(list.first);
            return Stack(children: [
              FlutterMap(
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: list.isEmpty ? 6 : 10,
                  onTap: (_, __) => setState(() => _selected = null),
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.student_housing',
                  ),
                  MarkerLayer(markers: [
                    for (final p in list)
                      Marker(
                        point: propertyPoint(p),
                        width: 84,
                        height: 60,
                        child: GestureDetector(
                          onTap: () => setState(() => _selected = p),
                          child: Column(children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                  color: _selected == p ? kLight : Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: kBlue)),
                              child: Text('${p['price']} DT',
                                  style: TextStyle(
                                      fontSize: 11, fontWeight: FontWeight.bold,
                                      color: _selected == p ? Colors.white : kBlue)),
                            ),
                            Icon(Icons.location_on, size: 32, color: p['available'] == false ? Colors.red : kBlue),
                          ]),
                        ),
                      ),
                  ]),
                  const SimpleAttributionWidget(source: Text('© OpenStreetMap contributors')),
                ],
              ),
              if (list.isEmpty) const EmptyState(Icons.map_outlined, 'Aucune annonce à afficher'),
              if (_selected != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 12,
                  child: PropertyCard(
                    p: _selected!,
                    onTap: () => Navigator.push(c, MaterialPageRoute(
                        builder: (_) => PropertyDetailsScreen(id: _selected!['id'] as int))),
                  ),
                ),
            ]);
          },
        ),
      );
}
