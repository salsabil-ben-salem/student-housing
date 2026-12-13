import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Chrome: localhost | Émulateur Android: 10.0.2.2 | Téléphone réel: --dart-define=API_HOST=IP_DU_PC
const _realDeviceHost = String.fromEnvironment('API_HOST', defaultValue: '');
String get baseUrl {
  if (_realDeviceHost.isNotEmpty) return 'http://$_realDeviceHost:8080';
  if (kIsWeb) return 'http://localhost:8080';
  return defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:8080'
      : 'http://localhost:8080';
}

class Api {
  static final Dio _dio = Dio(BaseOptions(baseUrl: baseUrl));
  static String? role;
  static int? userId;
  static SharedPreferences? _prefs;
  static final ValueNotifier<Set<int>> favIds = ValueNotifier<Set<int>>({});
  static final ValueNotifier<int> unread = ValueNotifier<int>(0);

  /// Appelé au démarrage : recharge la session (token) et le thème enregistrés.
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final t = _prefs!.getString('token');
    if (t != null) {
      _dio.options.headers['Authorization'] = 'Bearer $t';
      role = _prefs!.getString('role');
      userId = _prefs!.getInt('userId');
    }
  }

  static bool get hasSession => _prefs?.getString('token') != null;
  static bool get savedDark => _prefs?.getBool('dark') ?? false;
  static Future<void> saveDark(bool v) async => _prefs?.setBool('dark', v);

  static Future<void> auth(String path, Map<String, dynamic> data) async {
    final r = await _dio.post(path, data: data);
    final token = r.data['token'] as String;
    _dio.options.headers['Authorization'] = 'Bearer $token';
    role = r.data['role'] as String;
    userId = r.data['id'] as int;
    await _prefs?.setString('token', token);
    await _prefs?.setString('role', role!);
    await _prefs?.setInt('userId', userId!);
  }

  static Future<void> logout() async {
    _dio.options.headers.remove('Authorization');
    role = null;
    userId = null;
    favIds.value = {};
    unread.value = 0;
    await _prefs?.remove('token');
    await _prefs?.remove('role');
    await _prefs?.remove('userId');
  }

  /// Vérifie que le token enregistré est encore valide (sinon déconnexion).
  static Future<bool> validateSession() async {
    if (!hasSession) return false;
    try {
      await get('/users/me');
      return true;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await logout();
        return false;
      }
      return true; // serveur injoignable : on garde la session
    }
  }

  static Future<void> loadFavorites() async {
    if (role != 'STUDENT') return;
    try {
      final l = await list('/favorites');
      favIds.value = l.map((e) => e['id'] as int).toSet();
    } catch (_) {}
  }

  /// Ajoute ou retire un favori ; met à jour favIds partout (accueil, détail, favoris).
  static Future<void> toggleFavorite(int id) async {
    final on = favIds.value.contains(id);
    if (on) {
      await delete('/favorites/$id');
      favIds.value = {...favIds.value}..remove(id);
    } else {
      await post('/favorites', {'property_id': id});
      favIds.value = {...favIds.value, id};
    }
  }

  static Future<void> refreshUnread() async {
    try {
      final l = await list('/conversations');
      unread.value = l.fold<int>(0, (a, c) => a + ((c['unread'] ?? 0) as int));
    } catch (_) {}
  }

  static Future<dynamic> get(String path, {Map<String, dynamic>? q}) async =>
      (await _dio.get(path, queryParameters: q)).data;
  static Future<dynamic> post(String path, Map<String, dynamic> d) async =>
      (await _dio.post(path, data: d)).data;
  static Future<dynamic> put(String path, Map<String, dynamic> d) async =>
      (await _dio.put(path, data: d)).data;
  static Future<void> delete(String path) => _dio.delete(path);

  /// Envoie une photo (multipart, champ "photo").
  static Future<dynamic> upload(String path, String filePath, String filename) async {
    final form = FormData.fromMap({'photo': await MultipartFile.fromFile(filePath, filename: filename)});
    return (await _dio.post(path, data: form)).data;
  }

  static Future<List<Map<String, dynamic>>> list(String path, {Map<String, dynamic>? q}) async =>
      ((await get(path, q: q)) as List).cast<Map<String, dynamic>>();

  static String message(Object e) => e is DioException
      ? (e.response?.data is Map ? (e.response!.data['error']?.toString() ?? 'Erreur serveur') : 'Serveur injoignable')
      : '$e';
}
