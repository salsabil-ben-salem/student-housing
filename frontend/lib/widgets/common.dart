import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../services/api.dart';
import '../theme/app_theme.dart';

const kCities = [
  'Ariana', 'Béja', 'Ben Arous', 'Bizerte', 'Gabès', 'Gafsa', 'Jendouba', 'Kairouan',
  'Kasserine', 'Kébili', 'Le Kef', 'Mahdia', 'La Manouba', 'Médenine', 'Monastir', 'Nabeul',
  'Sfax', 'Sidi Bouzid', 'Siliana', 'Sousse', 'Tataouine', 'Tozeur', 'Tunis', 'Zaghouan',
];
const kUnis = [
  'Université de Tunis', 'Université de Tunis El Manar', 'Université de Carthage',
  'Université de la Manouba', 'Université de Sousse', 'Université de Monastir',
  'Université de Sfax', 'Université de Kairouan', 'Université de Gabès', 'Université de Gafsa',
  'Université de Jendouba', 'Université Ez-Zitouna', 'Université Virtuelle de Tunis',
  'Autre établissement',
];

void snack(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

String _abs(String u) => u.startsWith('http') ? u : '$baseUrl$u';

/// Toutes les photos de l'annonce (images[] du détail, ou image_url/cover de la liste).
List<String> propertyImageUrls(Map<String, dynamic> p) {
  final out = <String>[];
  final imgs = p['images'];
  if (imgs is List) {
    for (final f in imgs) {
      final u = (f is Map ? (f['url'] ?? f['image_url']) : f)?.toString() ?? '';
      if (u.isNotEmpty) out.add(_abs(u));
    }
  }
  if (out.isEmpty) {
    final u = (p['image_url'] ?? p['cover'])?.toString() ?? '';
    if (u.isNotEmpty) out.add(_abs(u));
  }
  return out;
}

String? propertyImageUrl(Map<String, dynamic> p) {
  final l = propertyImageUrls(p);
  return l.isEmpty ? null : l.first;
}

bool isNewProperty(Map<String, dynamic> p) {
  final d = DateTime.tryParse('${p['created_at'] ?? ''}');
  return d != null && DateTime.now().difference(d).inDays < 7;
}

class PropImage extends StatelessWidget {
  const PropImage({super.key, this.size = 96, this.height, this.url});
  final double size;
  final double? height;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      decoration: const BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [kBlue, kLight])),
      child: const Center(child: Icon(Icons.apartment_rounded, color: Colors.white70, size: 44)),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(height != null ? 0 : 14),
      child: SizedBox(
        width: height != null ? double.infinity : size,
        height: height ?? size,
        child: url == null
            ? placeholder
            : Image.network(url!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => placeholder,
                loadingBuilder: (_, child, prog) => prog == null ? child : placeholder),
      ),
    );
  }
}

class NewBadge extends StatelessWidget {
  const NewBadge({super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(8)),
        child: const Text('Nouveau',
            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
      );
}

class AppField extends StatelessWidget {
  const AppField(this.label, this.ctrl,
      {super.key, this.icon, this.obscure = false, this.maxLines = 1, this.type});
  final String label;
  final TextEditingController ctrl;
  final IconData? icon;
  final bool obscure;
  final int maxLines;
  final TextInputType? type;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: ctrl,
          obscureText: obscure,
          maxLines: maxLines,
          keyboardType: type,
          decoration: InputDecoration(
              labelText: label, prefixIcon: icon == null ? null : Icon(icon)),
        ),
      );
}

class BigButton extends StatelessWidget {
  const BigButton(this.text, this.onPressed, {super.key, this.outlined = false});
  final String text;
  final VoidCallback? onPressed;
  final bool outlined;
  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    const size = Size.fromHeight(52);
    return outlined
        ? OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(minimumSize: size, shape: shape),
            child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)))
        : FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(minimumSize: size, shape: shape),
            child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)));
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.available, {super.key});
  final bool available;
  @override
  Widget build(BuildContext context) {
    final c = available ? Colors.green : Colors.red;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(available ? Icons.circle : Icons.cancel, size: 10, color: c),
        const SizedBox(width: 4),
        Text(available ? 'Disponible' : 'Loué',
            style: TextStyle(color: c, fontWeight: FontWeight.w600, fontSize: 12)),
      ]),
    );
  }
}

/// Carte horizontale (favoris, mes annonces, liste complète).
class PropertyCard extends StatelessWidget {
  const PropertyCard({super.key, required this.p, required this.onTap, this.actions = const []});
  final Map<String, dynamic> p;
  final VoidCallback onTap;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(children: [
            Stack(children: [
              PropImage(url: propertyImageUrl(p)),
              if (isNewProperty(p)) const Positioned(top: 6, left: 6, child: NewBadge()),
            ]),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${p['price']} DT / mois',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: primary)),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.location_on_outlined, size: 15),
                  const SizedBox(width: 4),
                  Expanded(child: Text('${p['city']}', overflow: TextOverflow.ellipsis)),
                ]),
                Row(children: [
                  const Icon(Icons.meeting_room_outlined, size: 15),
                  Text(' ${p['rooms']} pièces'),
                  if (p['furnished'] == true) ...[
                    const SizedBox(width: 10),
                    const Icon(Icons.chair_outlined, size: 15),
                    const Text(' Meublé')
                  ]
                ]),
                const SizedBox(height: 6),
                StatusChip(p['available'] != false),
              ]),
            ),
            ...actions,
          ]),
        ),
      ),
    );
  }
}

/// Carte verticale pour le carrousel « Logements récents ».
class PropertyTile extends StatelessWidget {
  const PropertyTile({super.key, required this.p, required this.onTap, this.showFav = false});
  final Map<String, dynamic> p;
  final VoidCallback onTap;
  final bool showFav;
  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: 190,
      child: Card(
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.only(right: 12, bottom: 4),
        elevation: 1.5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          onTap: onTap,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Stack(children: [
              PropImage(height: 120, url: propertyImageUrl(p)),
              if (isNewProperty(p)) const Positioned(top: 8, left: 8, child: NewBadge()),
              if (showFav)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: FavButton(p['id'] as int, size: 20),
                  ),
                ),
            ]),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${p['price']} DT / mois',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: primary)),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.location_on_outlined, size: 14),
                  const SizedBox(width: 4),
                  Expanded(child: Text('${p['city']}', overflow: TextOverflow.ellipsis)),
                ]),
                const SizedBox(height: 2),
                Row(children: [
                  const Icon(Icons.meeting_room_outlined, size: 14),
                  Text(' ${p['rooms']}'),
                  if (p['furnished'] == true) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.chair_outlined, size: 14),
                    const Flexible(child: Text(' Meublé', overflow: TextOverflow.ellipsis)),
                  ],
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Galerie de photos (swipe + points) pour l'écran de détail.
class PropertyGallery extends StatefulWidget {
  const PropertyGallery({super.key, required this.p, this.height = 260});
  final Map<String, dynamic> p;
  final double height;
  @override
  State<PropertyGallery> createState() => _PropertyGalleryState();
}

class _PropertyGalleryState extends State<PropertyGallery> {
  int _i = 0;
  @override
  Widget build(BuildContext context) {
    final urls = propertyImageUrls(widget.p);
    if (urls.length < 2) {
      return PropImage(height: widget.height, url: urls.isEmpty ? null : urls.first);
    }
    return SizedBox(
      height: widget.height,
      child: Stack(children: [
        PageView.builder(
          itemCount: urls.length,
          onPageChanged: (i) => setState(() => _i = i),
          itemBuilder: (_, i) => PropImage(height: widget.height, url: urls[i]),
        ),
        Positioned(
          bottom: 10,
          left: 0,
          right: 0,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < urls.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _i ? 18 : 7,
                height: 7,
                decoration: BoxDecoration(
                    color: i == _i ? Colors.white : Colors.white54, borderRadius: BorderRadius.circular(4)),
              ),
          ]),
        ),
      ]),
    );
  }
}


// ---------- Coordonnées approximatives (carte + distance) ----------
// Positions approximatives des 24 gouvernorats (chef-lieu).
const kCityCoords = <String, LatLng>{
  'Ariana': LatLng(36.8665, 10.1647), 'Béja': LatLng(36.7256, 9.1817),
  'Ben Arous': LatLng(36.7531, 10.2189), 'Bizerte': LatLng(37.2744, 9.8739),
  'Gabès': LatLng(33.8815, 10.0982), 'Gafsa': LatLng(34.4250, 8.7842),
  'Jendouba': LatLng(36.5011, 8.7802), 'Kairouan': LatLng(35.6781, 10.0963),
  'Kasserine': LatLng(35.1676, 8.8365), 'Kébili': LatLng(33.7044, 8.9690),
  'Le Kef': LatLng(36.1826, 8.7148), 'Mahdia': LatLng(35.5047, 11.0622),
  'La Manouba': LatLng(36.8101, 10.0863), 'Médenine': LatLng(33.3549, 10.5055),
  'Monastir': LatLng(35.7643, 10.8113), 'Nabeul': LatLng(36.4513, 10.7357),
  'Sfax': LatLng(34.7406, 10.7603), 'Sidi Bouzid': LatLng(35.0382, 9.4849),
  'Siliana': LatLng(36.0849, 9.3708), 'Sousse': LatLng(35.8256, 10.6369),
  'Tataouine': LatLng(32.9297, 10.4518), 'Tozeur': LatLng(33.9197, 8.1335),
  'Tunis': LatLng(36.8065, 10.1815), 'Zaghouan': LatLng(36.4029, 10.1429),
};
// Positions approximatives des universités (« Autre établissement » : on utilise la ville).
const kUniCoords = <String, LatLng>{
  'Université de Tunis': LatLng(36.8008, 10.1853),
  'Université de Tunis El Manar': LatLng(36.8419, 10.1356),
  'Université de Carthage': LatLng(36.8453, 10.3228),
  'Université de la Manouba': LatLng(36.8148, 10.0987),
  'Université de Sousse': LatLng(35.8368, 10.5935),
  'Université de Monastir': LatLng(35.7611, 10.7918),
  'Université de Sfax': LatLng(34.7303, 10.7120),
  'Université de Kairouan': LatLng(35.6694, 10.1015),
  'Université de Gabès': LatLng(33.8860, 10.0830),
  'Université de Gafsa': LatLng(34.4250, 8.7842),
  'Université de Jendouba': LatLng(36.5011, 8.7802),
  'Université Ez-Zitouna': LatLng(36.7998, 10.1700),
  'Université Virtuelle de Tunis': LatLng(36.8420, 10.1370),
};

/// Position du logement : GPS enregistré, sinon université / ville (+ léger décalage pour séparer les pins).
LatLng propertyPoint(Map<String, dynamic> p) {
  final la = p['latitude'], lo = p['longitude'];
  if (la is num && lo is num) return LatLng(la.toDouble(), lo.toDouble());
  final base = kUniCoords['${p['university']}'] ?? kCityCoords['${p['city']}'] ?? const LatLng(36.8065, 10.1815);
  final id = (p['id'] is int) ? p['id'] as int : 0;
  final dx = ((id * 37) % 11 - 5) * 0.0012, dy = ((id * 53) % 11 - 5) * 0.0012;
  return LatLng(base.latitude + dx, base.longitude + dy);
}

// ---------- Cœur favori (rempli si déjà en favoris) ----------
class FavButton extends StatelessWidget {
  const FavButton(this.id, {super.key, this.size = 24});
  final int id;
  final double size;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Set<int>>(
        valueListenable: Api.favIds,
        builder: (c, favs, _) {
          final on = favs.contains(id);
          return IconButton(
            visualDensity: VisualDensity.compact,
            icon: Icon(on ? Icons.favorite : Icons.favorite_border, color: Colors.red, size: size),
            onPressed: () async {
              try {
                await Api.toggleFavorite(id);
              } catch (e) {
                if (c.mounted) snack(c, Api.message(e));
              }
            },
          );
        },
      );
}

// ---------- Écran vide ----------
class EmptyState extends StatelessWidget {
  const EmptyState(this.icon, this.title, {super.key, this.subtitle});
  final IconData icon;
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            CircleAvatar(
                radius: 44,
                backgroundColor: kLight.withValues(alpha: 0.15),
                child: Icon(icon, size: 44, color: kLight)),
            const SizedBox(height: 16),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(subtitle!, textAlign: TextAlign.center),
            ],
          ]),
        ),
      );
}

// ---------- Skeleton de chargement (sans package) ----------
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.count = 4, this.horizontal = false});
  final int count;
  final bool horizontal;
  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _box(double w, double h, {double r = 12}) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(r)));

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: Tween<double>(begin: 0.4, end: 1).animate(_c),
        child: widget.horizontal
            ? SizedBox(
                height: 236,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
                  children: [
                    for (var i = 0; i < widget.count; i++)
                      Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            _box(190, 120, r: 16),
                            const SizedBox(height: 10),
                            _box(110, 14),
                            const SizedBox(height: 8),
                            _box(150, 12),
                          ])),
                  ],
                ),
              )
            : Column(children: [
                for (var i = 0; i < widget.count; i++)
                  Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(children: [
                        _box(96, 96, r: 14),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          _box(120, 16),
                          const SizedBox(height: 10),
                          _box(double.infinity, 12),
                          const SizedBox(height: 8),
                          _box(80, 12),
                        ])),
                      ])),
              ]),
      );
}
