import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api.dart';
import '../widgets/common.dart';
import 'success_screen.dart';

class AddPropertyScreen extends StatefulWidget {
  const AddPropertyScreen({super.key, this.existing});
  final Map<String, dynamic>? existing;
  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  late final Map<String, dynamic> e = widget.existing ?? {};
  late final _title = TextEditingController(text: e['title']?.toString());
  late final _desc = TextEditingController(text: e['description']?.toString());
  late final _address = TextEditingController(text: e['address']?.toString());
  late final _price = TextEditingController(text: e['price']?.toString());
  late final _rooms = TextEditingController(text: (e['rooms'] ?? 1).toString());
  late String? _city = e['city'] as String?;
  late String? _uni = e['university'] as String?;
  late bool _furnished = e['furnished'] == true, _wifi = e['wifi'] == true,
      _ac = e['ac'] == true, _heating = e['heating'] == true, _available = e['available'] != false;
  bool _saving = false;
  final List<XFile> _photos = [];

  Future<void> _pickPhotos() async {
    try {
      final picked = await ImagePicker().pickMultiImage(imageQuality: 75, maxWidth: 1600);
      if (picked.isEmpty) return;
      setState(() => _photos.addAll(picked.take(8 - _photos.length)));
    } catch (_) {
      if (mounted) snack(context, 'Impossible d’ouvrir la galerie');
    }
  }

  /// Envoie les photos une par une ; renvoie le nombre d'échecs.
  Future<int> _uploadPhotos(int propertyId) async {
    var failed = 0;
    for (final x in _photos) {
      try {
        await Api.upload('/properties/$propertyId/images', x.path, x.name);
      } catch (_) {
        failed++;
      }
    }
    return failed;
  }

  Widget _photoPicker() => SizedBox(
        height: 110,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          if (_photos.length < 8)
            GestureDetector(
              onTap: _pickPhotos,
              child: Container(
                width: 110,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                    border: Border.all(color: Colors.blueAccent), borderRadius: BorderRadius.circular(14)),
                child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.add_a_photo_outlined, color: Colors.blueAccent, size: 30),
                  SizedBox(height: 6),
                  Text('Ajouter', style: TextStyle(color: Colors.blueAccent)),
                ]),
              ),
            ),
          for (var i = 0; i < _photos.length; i++)
            Stack(children: [
              Container(
                width: 110,
                height: 110,
                margin: const EdgeInsets.only(right: 10),
                child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(File(_photos[i].path), fit: BoxFit.cover)),
              ),
              Positioned(
                top: 4,
                right: 14,
                child: GestureDetector(
                  onTap: () => setState(() => _photos.removeAt(i)),
                  child: const CircleAvatar(
                      radius: 11, backgroundColor: Colors.black54, child: Icon(Icons.close, size: 14, color: Colors.white)),
                ),
              ),
            ]),
        ]),
      );

  Future<void> _save() async {
    final price = int.tryParse(_price.text.trim());
    if (_title.text.trim().isEmpty || _city == null || price == null) {
      return snack(context, 'Titre, ville et prix sont obligatoires');
    }
    final body = <String, dynamic>{
      'title': _title.text.trim(), 'description': _desc.text.trim(), 'address': _address.text.trim(),
      'city': _city, 'university': _uni, 'price': price, 'rooms': int.tryParse(_rooms.text) ?? 1,
      'furnished': _furnished, 'wifi': _wifi, 'ac': _ac, 'heating': _heating, 'available': _available,
    };
    setState(() => _saving = true);
    try {
      if (widget.existing == null) {
        final r = await Api.post('/properties', body);
        final failed = await _uploadPhotos(r['id'] as int);
        if (!mounted) return;
        if (failed > 0) snack(context, '$failed photo(s) non envoyée(s)');
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SuccessScreen()));
      } else {
        await Api.put('/properties/${e['id']}', body);
        final failed = await _uploadPhotos(e['id'] as int);
        if (!mounted) return;
        if (failed > 0) snack(context, '$failed photo(s) non envoyée(s)');
        Navigator.pop(context);
      }
    } catch (err) {
      if (mounted) snack(context, Api.message(err));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _drop(String label, String? v, List<String> items, ValueChanged<String?> on) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: DropdownButtonFormField<String>(
          value: v,
          isExpanded: true,
          decoration: InputDecoration(labelText: label),
          items: items.map((x) => DropdownMenuItem(value: x, child: Text(x, overflow: TextOverflow.ellipsis))).toList(),
          onChanged: on,
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.existing == null ? 'Ajouter une annonce' : 'Modifier l’annonce')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          _photoPicker(),
          const SizedBox(height: 16),
          AppField('Titre *', _title),
          AppField('Description', _desc, maxLines: 4),
          _drop('Ville *', _city, kCities, (v) => setState(() => _city = v)),
          _drop('Université proche', _uni, kUnis, (v) => setState(() => _uni = v)),
          AppField('Adresse', _address),
          Row(children: [
            Expanded(child: AppField('Prix mensuel (DT) *', _price, type: TextInputType.number)),
            const SizedBox(width: 12),
            Expanded(child: AppField('Pièces', _rooms, type: TextInputType.number)),
          ]),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Meublé'), value: _furnished, onChanged: (v) => setState(() => _furnished = v)),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Wi-Fi'), value: _wifi, onChanged: (v) => setState(() => _wifi = v)),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Climatisation'), value: _ac, onChanged: (v) => setState(() => _ac = v)),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Chauffage'), value: _heating, onChanged: (v) => setState(() => _heating = v)),
          if (widget.existing != null)
            SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Disponible (désactiver = marquer comme loué)'), value: _available, onChanged: (v) => setState(() => _available = v)),
          const SizedBox(height: 8),
          BigButton(widget.existing == null ? 'Publier l’annonce' : 'Enregistrer', _saving ? null : _save),
        ]),
      );
}
