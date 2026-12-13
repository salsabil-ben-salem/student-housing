import 'package:bcrypt/bcrypt.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:postgres/postgres.dart';
import 'package:student_housing_backend/auth.dart';
import 'package:student_housing_backend/db.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) return error(405, 'Method not allowed');
  final b = await context.request.json() as Map<String, dynamic>;
  final name = (b['full_name'] ?? '').toString().trim();
  final email = (b['email'] ?? '').toString().trim().toLowerCase();
  final password = (b['password'] ?? '').toString();
  final role = (b['role'] ?? 'STUDENT').toString().toUpperCase();
  if (name.isEmpty) return error(400, 'full_name requis');
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) return error(400, 'email invalide');
  if (password.length < 6) return error(400, 'mot de passe: 6 caractères minimum');
  if (role != 'STUDENT' && role != 'OWNER') return error(400, 'role invalide');
  final db = await getDb();
  try {
    final r = await db.execute(
      Sql.named('INSERT INTO users (full_name,email,phone,password,role) '
          'VALUES (@n,@e,@p,@h,@r) RETURNING id'),
      parameters: {
        'n': name, 'e': email, 'p': b['phone'],
        'h': BCrypt.hashpw(password, BCrypt.gensalt()), 'r': role,
      },
    );
    final id = r.first[0]! as int;
    return Response.json(statusCode: 201, body: {'token': signToken(id, role), 'id': id, 'role': role});
  } on ServerException catch (e) {
    if (e.code == '23505') return error(409, 'email déjà utilisé');
    rethrow;
  }
}
