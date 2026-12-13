import 'package:dart_frog/dart_frog.dart';
import 'package:postgres/postgres.dart';
import 'package:student_housing_backend/auth.dart';
import 'package:student_housing_backend/db.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  final pid = int.tryParse(id);
  if (pid == null) return error(400, 'id invalide');
  final db = await getDb();
  final method = context.request.method;
  if (method == HttpMethod.get) {
    final r = await db.execute(
      Sql.named('SELECT p.id,p.owner_id,p.title,p.description,p.city,p.university,p.address,p.price,'
          'p.rooms,p.area,p.available,p.furnished,p.wifi,p.ac,p.heating,p.latitude,p.longitude,u.full_name AS owner_name '
          'FROM properties p JOIN users u ON u.id=p.owner_id WHERE p.id=@id'),
      parameters: {'id': pid},
    );
    if (r.isEmpty) return error(404, 'logement introuvable');
    final map = r.first.toColumnMap();
    final imgs = await db.execute(
      Sql.named('SELECT url FROM property_photos WHERE property_id=@id ORDER BY id'),
      parameters: {'id': pid},
    );
    map['images'] = imgs.map((x) => x[0]).toList();
    return Response.json(body: map);
  }
  final u = currentUser(context);
  if (u == null) return error(401, 'authentification requise');
  if (u['role'] != 'OWNER') return error(403, 'réservé aux propriétaires');
  if (method == HttpMethod.put) {
    final b = await context.request.json() as Map<String, dynamic>;
    final r = await db.execute(
      Sql.named('UPDATE properties SET title=COALESCE(@t::text,title), description=COALESCE(@d::text,description), '
          'city=COALESCE(@c::text,city), university=COALESCE(@un::text,university), price=COALESCE(@p::int,price), '
          'rooms=COALESCE(@r::int,rooms), available=COALESCE(@av::boolean,available), '
          'furnished=COALESCE(@f::boolean,furnished), wifi=COALESCE(@w::boolean,wifi), '
          'ac=COALESCE(@ac::boolean,ac), heating=COALESCE(@h::boolean,heating), updated_at=NOW() '
          'WHERE id=@id AND owner_id=@o RETURNING id'),
      parameters: {
        'id': pid, 'o': u['id'], 't': b['title'], 'd': b['description'], 'c': b['city'], 'un': b['university'],
        'p': b['price'] is int ? b['price'] : null, 'r': b['rooms'] is int ? b['rooms'] : null,
        'av': b['available'] is bool ? b['available'] : null, 'f': b['furnished'] is bool ? b['furnished'] : null,
        'w': b['wifi'] is bool ? b['wifi'] : null, 'ac': b['ac'] is bool ? b['ac'] : null,
        'h': b['heating'] is bool ? b['heating'] : null,
      },
    );
    if (r.isEmpty) return error(404, 'annonce introuvable ou non autorisée');
    return Response.json(body: {'ok': true});
  }
  if (method == HttpMethod.delete) {
    final r = await db.execute(
      Sql.named('DELETE FROM properties WHERE id=@id AND owner_id=@o RETURNING id'),
      parameters: {'id': pid, 'o': u['id']},
    );
    if (r.isEmpty) return error(404, 'annonce introuvable ou non autorisée');
    return Response(statusCode: 204);
  }
  return error(405, 'Method not allowed');
}
