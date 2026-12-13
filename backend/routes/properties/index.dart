import 'package:dart_frog/dart_frog.dart';
import 'package:postgres/postgres.dart';
import 'package:student_housing_backend/auth.dart';
import 'package:student_housing_backend/db.dart';

Future<Response> onRequest(RequestContext context) async {
  final db = await getDb();
  switch (context.request.method) {
    case HttpMethod.get:
      final q = context.request.uri.queryParameters;
      final where = <String>[];
      final params = <String, Object?>{};
      if (q['city'] != null) { where.add('LOWER(city)=LOWER(@city)'); params['city'] = q['city']; }
      if (q['university'] != null) { where.add('LOWER(university)=LOWER(@uni)'); params['uni'] = q['university']; }
      if (q['q'] != null) { where.add('title ILIKE @kw'); params['kw'] = '%${q['q']}%'; }
      final minP = int.tryParse(q['min_price'] ?? '');
      final maxP = int.tryParse(q['max_price'] ?? '');
      final rooms = int.tryParse(q['rooms'] ?? '');
      if (minP != null) { where.add('price >= @minp'); params['minp'] = minP; }
      if (maxP != null) { where.add('price <= @maxp'); params['maxp'] = maxP; }
      if (rooms != null) { where.add('rooms >= @rooms'); params['rooms'] = rooms; }
      if (q['available'] == 'true') where.add('available = TRUE');
      if (q['furnished'] == 'true') where.add('furnished = TRUE');
      if (q['mine'] == 'true') {
        final u = currentUser(context);
        if (u == null) return error(401, 'authentification requise');
        where.add('p.owner_id = @me');
        params['me'] = u['id'];
      }
      final sql = 'SELECT p.id, p.owner_id, p.title, p.description, p.city, p.university, p.address, '
          'p.price, p.rooms, p.area, p.available, p.furnished, p.wifi, p.ac, p.heating, '
          'p.latitude, p.longitude, '
          r'''to_char(p.created_at AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"') AS created_at, '''
          '(SELECT ph.url FROM property_photos ph WHERE ph.property_id = p.id ORDER BY ph.id LIMIT 1) AS image_url '
          'FROM properties p '
          '${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'} ORDER BY p.created_at DESC';
      final rows = await db.execute(Sql.named(sql), parameters: params);
      return Response.json(body: rows.map((r) => r.toColumnMap()).toList());
    case HttpMethod.post:
      final u = currentUser(context);
      if (u == null) return error(401, 'authentification requise');
      if (u['role'] != 'OWNER') return error(403, 'réservé aux propriétaires');
      final b = await context.request.json() as Map<String, dynamic>;
      final title = (b['title'] ?? '').toString().trim();
      final city = (b['city'] ?? '').toString().trim();
      final price = b['price'];
      if (title.isEmpty || city.isEmpty || price is! int || price < 0) {
        return error(400, 'title, city et price (entier) requis');
      }
      final r = await db.execute(
        Sql.named('INSERT INTO properties (owner_id,title,description,city,university,address,price,rooms,area,furnished,wifi,ac,heating,latitude,longitude) '
            'VALUES (@o,@t,@d,@c,@u,@a,@p,@r,@ar,@f,@w,@ac,@h,@lat,@lng) RETURNING id'),
        parameters: {
          'o': u['id'], 't': title, 'd': b['description'], 'c': city, 'u': b['university'],
          'a': b['address'], 'p': price, 'r': b['rooms'] is int ? b['rooms'] : 1,
          'ar': b['area'] is int ? b['area'] : null,
          'f': b['furnished'] == true, 'w': b['wifi'] == true, 'ac': b['ac'] == true, 'h': b['heating'] == true,
          'lat': b['latitude'] is num ? (b['latitude'] as num).toDouble() : null,
          'lng': b['longitude'] is num ? (b['longitude'] as num).toDouble() : null,
        },
      );
      return Response.json(statusCode: 201, body: {'id': r.first[0]});
    default:
      return error(405, 'Method not allowed');
  }
}
