import 'package:bcrypt/bcrypt.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:postgres/postgres.dart';
import 'package:student_housing_backend/auth.dart';
import 'package:student_housing_backend/db.dart';

/// 8 derniers chiffres (numéro tunisien avec ou sans +216).
String _last8(String s) {
  final d = s.replaceAll(RegExp(r'\D'), '');
  return d.length >= 8 ? d.substring(d.length - 8) : '';
}

/// Réinitialisation: email + téléphone du compte doivent correspondre.
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) return error(405, 'Method not allowed');
  final b = await context.request.json() as Map<String, dynamic>;
  final email = (b['email'] ?? '').toString().trim().toLowerCase();
  final phone = _last8((b['phone'] ?? '').toString());
  final pw = (b['new_password'] ?? '').toString();
  if (email.isEmpty || phone.isEmpty) return error(400, 'email et téléphone requis');
  if (pw.length < 6) return error(400, 'mot de passe: 6 caractères minimum');
  final db = await getDb();
  final r = await db.execute(
    Sql.named('SELECT id, phone FROM users WHERE email=@e'),
    parameters: {'e': email},
  );
  final stored = r.isEmpty ? '' : _last8((r.first[1] ?? '').toString());
  if (r.isEmpty || stored.isEmpty || stored != phone) {
    return error(400, 'email ou téléphone incorrect');
  }
  await db.execute(
    Sql.named('UPDATE users SET password=@h, updated_at=NOW() WHERE id=@id'),
    parameters: {'id': r.first[0], 'h': BCrypt.hashpw(pw, BCrypt.gensalt())},
  );
  return Response.json(body: {'ok': true});
}
