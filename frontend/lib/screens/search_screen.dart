import 'package:flutter/material.dart';
import '../widgets/common.dart';

const kSorts = {
  'recent': 'Plus récent',
  'price_asc': 'Prix croissant',
  'price_desc': 'Prix décroissant',
  'distance': 'Distance (université choisie)',
};

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initial = const {}});
  final Map<String, dynamic> initial;
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final _kw = TextEditingController(text: widget.initial['q']?.toString());
  late final _min = TextEditingController(text: widget.initial['min_price']?.toString());
  late final _max = TextEditingController(text: widget.initial['max_price']?.toString());
  late String? _city = widget.initial['city'] as String?;
  late String? _uni = widget.initial['university'] as String?;
  late int? _rooms = int.tryParse('${widget.initial['rooms'] ?? ''}');
  late bool _furnished = widget.initial['furnished'] == 'true';
  late bool _available = widget.initial['available'] == 'true';
  late String? _sort = widget.initial['sort'] as String?;
  late String? _nearUni = widget.initial['near_uni'] as String?;
  late num? _nearKm = widget.initial['near_km'] as num?;

  Widget _drop<T>(String label, T? value, Map<T, String> items, String all, ValueChanged<T?> on) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: DropdownButtonFormField<T?>(
          value: value,
          isExpanded: true,
          decoration: InputDecoration(labelText: label),
          items: [
            DropdownMenuItem<T?>(value: null, child: Text(all)),
            ...items.entries.map((e) => DropdownMenuItem<T?>(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis))),
          ],
          onChanged: on,
        ),
      );

  Map<String, String> _same(List<String> l) => {for (final e in l) e: e};

  void _apply() => Navigator.pop(context, <String, dynamic>{
        if (_kw.text.trim().isNotEmpty) 'q': _kw.text.trim(),
        if (_city != null) 'city': _city,
        if (_uni != null) 'university': _uni,
        if (_min.text.trim().isNotEmpty) 'min_price': _min.text.trim(),
        if (_max.text.trim().isNotEmpty) 'max_price': _max.text.trim(),
        if (_rooms != null) 'rooms': _rooms,
        if (_furnished) 'furnished': 'true',
        if (_available) 'available': 'true',
        if (_sort != null && _sort != 'recent') 'sort': _sort,
        if (_nearUni != null) 'near_uni': _nearUni,
        if (_nearUni != null && _nearKm != null) 'near_km': _nearKm,
      });

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Recherche avancée')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          AppField('Mot-clé...', _kw, icon: Icons.search),
          _drop<String>('Ville', _city, _same(kCities), 'Toutes les villes', (v) => setState(() => _city = v)),
          _drop<String>('Université', _uni, _same(kUnis), 'Toutes les universités', (v) => setState(() => _uni = v)),
          Row(children: [
            Expanded(child: AppField('Prix minimum (DT)', _min, type: TextInputType.number)),
            const SizedBox(width: 12),
            Expanded(child: AppField('Prix maximum (DT)', _max, type: TextInputType.number)),
          ]),
          _drop<int>('Nombre de pièces (min.)', _rooms, {for (final i in [1, 2, 3, 4, 5]) i: '$i'}, 'Toutes les pièces', (v) => setState(() => _rooms = v)),
          _drop<String>('Proche de l’université', _nearUni, _same(kUnis), 'Pas de filtre distance', (v) => setState(() => _nearUni = v)),
          if (_nearUni != null)
            _drop<num>('Distance maximale', _nearKm, <num, String>{1: '1 km', 3: '3 km', 5: '5 km', 10: '10 km', 20: '20 km'}, 'Toutes distances', (v) => setState(() => _nearKm = v)),
          _drop<String>('Trier par', _sort, kSorts, 'Plus récent', (v) => setState(() => _sort = v)),
          CheckboxListTile(
              contentPadding: EdgeInsets.zero, value: _furnished, title: const Text('Meublé uniquement'),
              onChanged: (v) => setState(() => _furnished = v ?? false)),
          CheckboxListTile(
              contentPadding: EdgeInsets.zero, value: _available, title: const Text('Disponible uniquement'),
              onChanged: (v) => setState(() => _available = v ?? false)),
          const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text('La distance est calculée à partir de positions approximatives (centre de la ville / campus).',
                  style: TextStyle(fontSize: 12))),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: BigButton('Réinitialiser', () => Navigator.pop(context, <String, dynamic>{}), outlined: true)),
            const SizedBox(width: 12),
            Expanded(child: BigButton('Rechercher', _apply)),
          ]),
        ]),
      );
}
