import 'package:flutter/material.dart';
import '../services/api.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';

class PropertyDetailsScreen extends StatefulWidget {
  const PropertyDetailsScreen({super.key, required this.id});
  final int id;
  @override
  State<PropertyDetailsScreen> createState() => _PropertyDetailsScreenState();
}

class _PropertyDetailsScreenState extends State<PropertyDetailsScreen> {
  late Future<dynamic> _future = Api.get('/properties/${widget.id}');

  Future<void> _toggleRented(Map<String, dynamic> p) async {
    final nowAvailable = p['available'] != true;
    try {
      await Api.put('/properties/${p['id']}', {'available': nowAvailable});
      if (!mounted) return;
      snack(context, nowAvailable ? 'Annonce marquée comme disponible' : 'Annonce marquée comme louée');
      setState(() { _future = Api.get('/properties/${widget.id}'); });
    } catch (e) {
      if (mounted) snack(context, Api.message(e));
    }
  }

  Future<void> _contact(Map<String, dynamic> p) async {
    try {
      final r = await Api.post('/conversations', {'property_id': p['id']});
      if (!mounted) return;
      Navigator.push(context, MaterialPageRoute(
          builder: (_) => ChatScreen(conversationId: r['id'] as int, name: '${p['owner_name']}')));
    } catch (e) {
      if (mounted) snack(context, Api.message(e));
    }
  }

  Widget _chip(IconData i, String t) => Chip(avatar: Icon(i, size: 16), label: Text(t));

  @override
  Widget build(BuildContext context) => Scaffold(
        body: FutureBuilder<dynamic>(
          future: _future,
          builder: (c, s) {
            if (s.connectionState != ConnectionState.done) return const SafeArea(child: Skeleton(count: 3));
            if (s.hasError) return Center(child: Text(Api.message(s.error!)));
            final p = s.data as Map<String, dynamic>;
            return Column(children: [
              Expanded(
                child: ListView(padding: EdgeInsets.zero, children: [
                  Stack(children: [
                    PropertyGallery(p: p),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: CircleAvatar(
                          backgroundColor: Colors.white,
                          child: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(c)),
                        ),
                      ),
                    ),
                    if (Api.role == 'STUDENT')
                      Positioned(
                        top: 0,
                        right: 0,
                        child: SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: CircleAvatar(backgroundColor: Colors.white, child: FavButton(p['id'] as int)),
                          ),
                        ),
                      ),
                  ]),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text('${p['price']} DT / mois',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kLight)),
                        StatusChip(p['available'] == true),
                      ]),
                      const SizedBox(height: 6),
                      Text('${p['title']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      Row(children: [
                        const Icon(Icons.location_on_outlined, size: 16),
                        Text(' ${p['city']}${p['address'] != null ? ', ${p['address']}' : ''}'),
                      ]),
                      if (p['university'] != null) Text('🎓 ${p['university']}'),
                      const SizedBox(height: 12),
                      Wrap(spacing: 8, children: [
                        _chip(Icons.meeting_room_outlined, '${p['rooms']} pièces'),
                        if (p['furnished'] == true) _chip(Icons.chair_outlined, 'Meublé'),
                        if (p['area'] != null) _chip(Icons.square_foot, '${p['area']} m²'),
                      ]),
                      const SizedBox(height: 12),
                      const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('${p['description'] ?? 'Aucune description.'}'),
                      const SizedBox(height: 12),
                      const Text('Équipements', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Wrap(spacing: 8, children: [
                        if (p['wifi'] == true) _chip(Icons.wifi, 'Wi-Fi'),
                        if (p['ac'] == true) _chip(Icons.ac_unit, 'Climatisation'),
                        if (p['heating'] == true) _chip(Icons.local_fire_department_outlined, 'Chauffage'),
                      ]),
                      const SizedBox(height: 8),
                      Text('Propriétaire : ${p['owner_name']}'),
                    ]),
                  ),
                ]),
              ),
              if (Api.role == 'OWNER' && p['owner_id'] == Api.userId)
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: BigButton(p['available'] == true ? 'Marquer comme loué' : 'Marquer comme disponible',
                        () => _toggleRented(p)),
                  ),
                ),
              if (Api.role == 'STUDENT')
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: BigButton('Contacter le propriétaire', () => _contact(p)),
                  ),
                ),
            ]);
          },
        ),
      );
}
