import 'dart:io';
import 'package:dart_frog/dart_frog.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';

final _secret = SecretKey(Platform.environment['JWT_SECRET'] ?? 'dev-secret-change-me');

String signToken(int id, String role) =>
    JWT({'id': id, 'role': role}).sign(_secret, expiresIn: const Duration(days: 7));

/// Returns {'id': int, 'role': String} or null if the token is missing/invalid.
Map<String, dynamic>? currentUser(RequestContext context) {
  final h = context.request.headers['authorization'];
  if (h == null || !h.startsWith('Bearer ')) return null;
  try {
    return Map<String, dynamic>.from(JWT.verify(h.substring(7), _secret).payload as Map);
  } catch (_) {
    return null;
  }
}

Response error(int status, String message) =>
    Response.json(statusCode: status, body: {'error': message});
