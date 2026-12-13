import 'dart:io';
import 'package:postgres/postgres.dart';

Connection? _conn;

Future<Connection> getDb() async {
  final env = Platform.environment;
  return _conn ??= await Connection.open(
    Endpoint(
      host: env['DB_HOST'] ?? 'localhost',
      port: int.parse(env['DB_PORT'] ?? '5432'),
      database: env['DB_NAME'] ?? 'student_housing',
      username: env['DB_USER'] ?? 'postgres',
      password: env['DB_PASSWORD'] ?? 'postgres',
    ),
    settings: const ConnectionSettings(sslMode: SslMode.disable),
  );
}
