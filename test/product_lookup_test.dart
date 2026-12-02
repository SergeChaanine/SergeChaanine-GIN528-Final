import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocket_pantry/product_lookup.dart';

void main() {
  test('Lookup sends the barcode and reads the product name', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(
        request.url.toString(),
        'https://world.openfoodfacts.org/api/v2/product/3017624010701.json'
        '?fields=product_name',
      );
      expect(request.headers['user-agent'], startsWith('PocketPantry/'));
      return http.Response(
        '{"status":1,"product":{"product_name":" Nutella "}}',
        200,
      );
    });

    expect(await lookupProductName('3017624010701', client: client), 'Nutella');
  });

  test('Unknown products and products without a name return null', () async {
    for (final response in [
      http.Response('{"status":0}', 200),
      http.Response('{"status":1,"product":{"product_name":" "}}', 200),
      http.Response('', 404),
    ]) {
      final client = MockClient((_) async => response);
      expect(await lookupProductName('0000000000000', client: client), isNull);
    }
  });

  test('Server failures propagate to the form', () async {
    final client = MockClient((_) async => http.Response('', 503));

    await expectLater(
      lookupProductName('3017624010701', client: client),
      throwsA(isA<http.ClientException>()),
    );
  });
}
