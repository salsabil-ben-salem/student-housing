import 'package:bcrypt/bcrypt.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:postgres/postgres.dart';
import 'package:student_housing_backend/auth.dart';
import 'package:student_housing_backend/db.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) return error(405, 'Method not allowed');
  final b = await context.request.json() as Map<String, dynamic>;
  final email = (b['email'] ?? '').toString().trim().toLowerCase();
  final password = (b['password'] ?? '').toString();
  final db = await getDb();
  final r = await db.execute(
    Sql.named('SELECT id, password, role FROM users WHERE email=@e'),
    parameters: {'e': email},
  );
  if (r.isEmpty || !BCrypt.checkpw(password, r.first[1]! as String)) {
    return error(401, 'email ou mot de passe incorrect');
  }
  final id = r.first[0]! as int;
  final role = r.first[2]! as String;
  return Response.json(body: {'token': signToken(id, role), 'id': id, 'role': role});
}
