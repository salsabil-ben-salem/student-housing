import 'package:dart_frog/dart_frog.dart';
import 'package:postgres/postgres.dart';
import 'package:student_housing_backend/auth.dart';
import 'package:student_housing_backend/db.dart';

Future<bool> _isMember(Connection db, int conv, Object? user) async {
  final r = await db.execute(
    Sql.named('SELECT 1 FROM conversations WHERE id=@c AND (student_id=@u OR owner_id=@u)'),
    parameters: {'c': conv, 'u': user},
  );
  return r.isNotEmpty;
}

Future<Response> onRequest(RequestContext context) async {
  final u = currentUser(context);
  if (u == null) return error(401, 'authentification requise');
  final db = await getDb();
  if (context.request.method == HttpMethod.get) {
    final conv = int.tryParse(context.request.uri.queryParameters['conversation_id'] ?? '');
    if (conv == null) return error(400, 'conversation_id requis');
    if (!await _isMember(db, conv, u['id'])) return error(403, 'accès refusé');
    await db.execute(
      Sql.named('UPDATE messages SET is_read=TRUE WHERE conversation_id=@c AND sender_id<>@u'),
      parameters: {'c': conv, 'u': u['id']},
    );
    final rows = await db.execute(
      Sql.named("SELECT id, sender_id, message, is_read, to_char(sent_at,'HH24:MI') AS time "
          'FROM messages WHERE conversation_id=@c ORDER BY sent_at, id'),
      parameters: {'c': conv},
    );
    return Response.json(body: rows.map((r) => r.toColumnMap()).toList());
  }
  if (context.request.method == HttpMethod.post) {
    final b = await context.request.json() as Map<String, dynamic>;
    final conv = b['conversation_id'];
    final text = (b['message'] ?? '').toString().trim();
    if (conv is! int || text.isEmpty) return error(400, 'conversation_id et message requis');
    if (!await _isMember(db, conv, u['id'])) return error(403, 'accès refusé');
    final r = await db.execute(
      Sql.named('INSERT INTO messages (conversation_id,sender_id,message) VALUES (@c,@u,@m) RETURNING id'),
      parameters: {'c': conv, 'u': u['id'], 'm': text},
    );
    return Response.json(statusCode: 201, body: {'id': r.first[0]});
  }
  return error(405, 'Method not allowed');
}
