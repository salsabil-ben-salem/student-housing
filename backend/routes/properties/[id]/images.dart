import 'dart:io';
import 'dart:math';
import 'package:dart_frog/dart_frog.dart';
import 'package:postgres/postgres.dart';
import 'package:student_housing_backend/auth.dart';
import 'package:student_housing_backend/db.dart';

const _allowed = {'jpg', 'jpeg', 'png', 'webp'};
const _maxBytes = 8 * 1024 * 1024;

/// POST /properties/{id}/images  (multipart/form-data, champ "photo")
Future<Response> onRequest(RequestContext context, String id) async {
  final pid = int.tryParse(id);
  if (pid == null) return error(400, 'id invalide');
  if (context.request.method != HttpMethod.post) return error(405, 'Method not allowed');
  final u = currentUser(context);
  if (u == null) return error(401, 'authentification requise');
  if (u['role'] != 'OWNER') return error(403, 'réservé aux propriétaires');

  final db = await getDb();
  final own = await db.execute(
    Sql.named('SELECT 1 FROM properties WHERE id=@id AND owner_id=@o'),
    parameters: {'id': pid, 'o': u['id']},
  );
  if (own.isEmpty) return error(404, 'annonce introuvable ou non autorisée');

  final form = await context.request.formData();
  final file = form.files['photo'];
  if (file == null) return error(400, 'champ "photo" requis');
  final bytes = await file.readAsBytes();
  if (bytes.isEmpty || bytes.length > _maxBytes) {
    return error(400, 'image vide ou trop lourde (8 Mo maximum)');
  }
  final ext = file.name.contains('.') ? file.name.split('.').last.toLowerCase() : '';
  if (!_allowed.contains(ext)) return error(400, 'format non supporté (jpg, png, webp)');

  final dir = Directory('uploads');
  if (!dir.existsSync()) dir.createSync(recursive: true);
  final name = '${DateTime.now().microsecondsSinceEpoch}_${Random.secure().nextInt(1 << 31)}.$ext';
  await File('${dir.path}/$name').writeAsBytes(bytes);

  final url = '/uploads/$name';
  final r = await db.execute(
    Sql.named('INSERT INTO property_photos (property_id, url) VALUES (@p, @u) RETURNING id'),
    parameters: {'p': pid, 'u': url},
  );
  return Response.json(statusCode: 201, body: {'id': r.first[0], 'url': url});
}
