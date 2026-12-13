import 'package:dart_frog/dart_frog.dart';
import 'package:postgres/postgres.dart';
import 'package:student_housing_backend/auth.dart';
import 'package:student_housing_backend/db.dart';

Future<Response> onRequest(RequestContext context) async {
  final u = currentUser(context);
  if (u == null) return error(401, 'authentification requise');
  final db = await getDb();
  if (context.request.method == HttpMethod.get) {
    final rows = await db.execute(
      Sql.named('SELECT p.id, p.title, p.city, p.university, p.price, p.rooms, p.available, p.furnished, '
          "to_char(p.created_at AT TIME ZONE 'UTC', 'YYYY-MM-DD\"T\"HH24:MI:SS\"Z\"') AS created_at, "
          '(SELECT ph.url FROM property_photos ph WHERE ph.property_id = p.id ORDER BY ph.id LIMIT 1) AS image_url '
          'FROM favorites f JOIN properties p ON p.id=f.property_id WHERE f.user_id=@u'),
      parameters: {'u': u['id']},
    );
    return Response.json(body: rows.map((r) => r.toColumnMap()).toList());
  }
  if (context.request.method == HttpMethod.post) {
    final b = await context.request.json() as Map<String, dynamic>;
    if (b['property_id'] is! int) return error(400, 'property_id requis');
    await db.execute(
      Sql.named('INSERT INTO favorites (user_id,property_id) VALUES (@u,@p) ON CONFLICT DO NOTHING'),
      parameters: {'u': u['id'], 'p': b['property_id']},
    );
    return Response.json(statusCode: 201, body: {'ok': true});
  }
  return error(405, 'Method not allowed');
}
