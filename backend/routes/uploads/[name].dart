import 'dart:io';
import 'package:dart_frog/dart_frog.dart';
import 'package:student_housing_backend/auth.dart';

/// GET /uploads/{name} : sert une photo enregistrée dans le dossier uploads/
Future<Response> onRequest(RequestContext context, String name) async {
  if (context.request.method != HttpMethod.get) return error(405, 'Method not allowed');
  if (!RegExp(r'^[A-Za-z0-9_.-]+$').hasMatch(name) || name.contains('..')) {
    return error(400, 'nom invalide');
  }
  final f = File('uploads/$name');
  if (!f.existsSync()) return error(404, 'image introuvable');
  final ext = name.split('.').last.toLowerCase();
  final type = ext == 'png' ? 'image/png' : ext == 'webp' ? 'image/webp' : 'image/jpeg';
  return Response.bytes(
    body: await f.readAsBytes(),
    headers: {'content-type': type, 'cache-control': 'public, max-age=86400'},
  );
}
