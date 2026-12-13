import 'package:dart_frog/dart_frog.dart';
import 'package:postgres/postgres.dart';
import 'package:student_housing_backend/auth.dart';
import 'package:student_housing_backend/db.dart';

Future<Response> onRequest(RequestContext context, String propertyId) async {
  final u = currentUser(context);
  if (u == null) return error(401, 'authentification requise');
  if (context.request.method != HttpMethod.delete) return error(405, 'Method not allowed');
  final db = await getDb();
  await db.execute(
    Sql.named('DELETE FROM favorites WHERE user_id=@u AND property_id=@p'),
    parameters: {'u': u['id'], 'p': int.tryParse(propertyId) ?? -1},
  );
  return Response(statusCode: 204);
}
