// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, implicit_dynamic_list_literal

import 'dart:io';

import 'package:dart_frog/dart_frog.dart';


import '../routes/users/me.dart' as users_me;
import '../routes/uploads/[name].dart' as uploads_$name;
import '../routes/properties/index.dart' as properties_index;
import '../routes/properties/[id]/index.dart' as properties_$id_index;
import '../routes/properties/[id]/images.dart' as properties_$id_images;
import '../routes/messages/index.dart' as messages_index;
import '../routes/favorites/index.dart' as favorites_index;
import '../routes/favorites/[propertyId].dart' as favorites_$property_id;
import '../routes/conversations/index.dart' as conversations_index;
import '../routes/auth/reset-password.dart' as auth_reset_password;
import '../routes/auth/register.dart' as auth_register;
import '../routes/auth/login.dart' as auth_login;


void main() async {
  final address = InternetAddress.tryParse('') ?? InternetAddress.anyIPv6;
  final port = int.tryParse(Platform.environment['PORT'] ?? '8080') ?? 8080;
  hotReload(() => createServer(address, port));
}

Future<HttpServer> createServer(InternetAddress address, int port) {
  final handler = Cascade().add(buildRootHandler()).handler;
  return serve(handler, address, port);
}

Handler buildRootHandler() {
  final pipeline = const Pipeline();
  final router = Router()
    ..mount('/auth', (context) => buildAuthHandler()(context))
    ..mount('/conversations', (context) => buildConversationsHandler()(context))
    ..mount('/favorites', (context) => buildFavoritesHandler()(context))
    ..mount('/messages', (context) => buildMessagesHandler()(context))
    ..mount('/properties', (context) => buildPropertiesHandler()(context))
    ..mount('/uploads', (context) => buildUploadsHandler()(context))
    ..mount('/users', (context) => buildUsersHandler()(context))
    ..mount('/properties/<id>', (context,id,) => buildProperties$idHandler(id,)(context));
  return pipeline.addHandler(router);
}

Handler buildAuthHandler() {
  final pipeline = const Pipeline();
  final router = Router()
    ..all('/login', (context) => auth_login.onRequest(context,))..all('/register', (context) => auth_register.onRequest(context,))..all('/reset-password', (context) => auth_reset_password.onRequest(context,));
  return pipeline.addHandler(router);
}

Handler buildConversationsHandler() {
  final pipeline = const Pipeline();
  final router = Router()
    ..all('/', (context) => conversations_index.onRequest(context,));
  return pipeline.addHandler(router);
}

Handler buildFavoritesHandler() {
  final pipeline = const Pipeline();
  final router = Router()
    ..all('/<propertyId>', (context,propertyId,) => favorites_$property_id.onRequest(context,propertyId,))..all('/', (context) => favorites_index.onRequest(context,));
  return pipeline.addHandler(router);
}

Handler buildMessagesHandler() {
  final pipeline = const Pipeline();
  final router = Router()
    ..all('/', (context) => messages_index.onRequest(context,));
  return pipeline.addHandler(router);
}

Handler buildPropertiesHandler() {
  final pipeline = const Pipeline();
  final router = Router()
    ..all('/', (context) => properties_index.onRequest(context,));
  return pipeline.addHandler(router);
}

Handler buildUploadsHandler() {
  final pipeline = const Pipeline();
  final router = Router()
    ..all('/<name>', (context,name,) => uploads_$name.onRequest(context,name,));
  return pipeline.addHandler(router);
}

Handler buildUsersHandler() {
  final pipeline = const Pipeline();
  final router = Router()
    ..all('/me', (context) => users_me.onRequest(context,));
  return pipeline.addHandler(router);
}

Handler buildProperties$idHandler(String id,) {
  final pipeline = const Pipeline();
  final router = Router()
    ..all('/images', (context) => properties_$id_images.onRequest(context,id,))..all('/', (context) => properties_$id_index.onRequest(context,id,));
  return pipeline.addHandler(router);
}

