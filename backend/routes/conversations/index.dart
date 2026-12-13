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
      Sql.named('SELECT c.id, c.property_id, '
          'CASE WHEN c.student_id=@u THEN o.full_name ELSE s.full_name END AS name, '
          '(SELECT message FROM messages m WHERE m.conversation_id=c.id ORDER BY m.sent_at DESC, m.id DESC LIMIT 1) AS last_message, '
          "(SELECT to_char(m.sent_at,'DD/MM HH24:MI') FROM messages m WHERE m.conversation_id=c.id ORDER BY m.sent_at DESC, m.id DESC LIMIT 1) AS time, "
          '(SELECT COUNT(*) FROM messages m WHERE m.conversation_id=c.id AND m.sender_id<>@u AND NOT m.is_read)::int AS unread '
          'FROM conversations c JOIN users s ON s.id=c.student_id JOIN users o ON o.id=c.owner_id '
          'WHERE c.student_id=@u OR c.owner_id=@u ORDER BY c.id DESC'),
      parameters: {'u': u['id']},
    );
    return Response.json(body: rows.map((r) => r.toColumnMap()).toList());
  }
  if (context.request.method == HttpMethod.post) {
    if (u['role'] != 'STUDENT') return error(403, 'réservé aux étudiants');
    final b = await context.request.json() as Map<String, dynamic>;
    if (b['property_id'] is! int) return error(400, 'property_id requis');
    final p = await db.execute(
      Sql.named('SELECT owner_id FROM properties WHERE id=@p'),
      parameters: {'p': b['property_id']},
    );
    if (p.isEmpty) return error(404, 'logement introuvable');
    final owner = p.first[0]! as int;
    final ex = await db.execute(
      Sql.named('SELECT id FROM conversations WHERE student_id=@s AND owner_id=@o AND property_id=@p'),
      parameters: {'s': u['id'], 'o': owner, 'p': b['property_id']},
    );
    if (ex.isNotEmpty) return Response.json(body: {'id': ex.first[0]});
    final r = await db.execute(
      Sql.named('INSERT INTO conversations (student_id,owner_id,property_id) VALUES (@s,@o,@p) RETURNING id'),
      parameters: {'s': u['id'], 'o': owner, 'p': b['property_id']},
    );
    return Response.json(statusCode: 201, body: {'id': r.first[0]});
  }
  return error(405, 'Method not allowed');
}
