import 'package:bcrypt/bcrypt.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:postgres/postgres.dart';
import 'package:student_housing_backend/auth.dart';
import 'package:student_housing_backend/db.dart';

Future<Response> onRequest(RequestContext context) async {
  final u = currentUser(context);
  if (u == null) return error(401, 'authentification requise');
  final db = await getDb();
  if (context.request.method == HttpMethod.put) {
    final b = await context.request.json() as Map<String, dynamic>;
    await db.execute(
      Sql.named('UPDATE users SET full_name=COALESCE(@n::text,full_name), phone=COALESCE(@p::text,phone), updated_at=NOW() WHERE id=@id'),
      parameters: {'id': u['id'], 'n': b['full_name'], 'p': b['phone']},
    );
    final pw = b['password'];
    if (pw != null) {
      if (pw is! String || pw.length < 6) return error(400, 'mot de passe: 6 caractères minimum');
      await db.execute(
        Sql.named('UPDATE users SET password=@h WHERE id=@id'),
        parameters: {'id': u['id'], 'h': BCrypt.hashpw(pw, BCrypt.gensalt())},
      );
    }
  } else if (context.request.method != HttpMethod.get) {
    return error(405, 'Method not allowed');
  }
  final r = await db.execute(
    Sql.named('SELECT id, full_name, email, phone, role, profile_image FROM users WHERE id=@id'),
    parameters: {'id': u['id']},
  );
  if (r.isEmpty) return error(404, 'utilisateur introuvable');
  return Response.json(body: r.first.toColumnMap());
}
