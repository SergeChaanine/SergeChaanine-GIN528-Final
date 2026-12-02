import 'dart:convert';

import 'package:http/http.dart' as http;

Future<String?> lookupProductName(String barcode, {http.Client? client}) async {
  final url = Uri(
    scheme: 'https',
    host: 'world.openfoodfacts.org',
    pathSegments: ['api', 'v2', 'product', '$barcode.json'],
    queryParameters: {'fields': 'product_name'},
  );
  final connection = client ?? http.Client();
  try {
    final response = await connection
        .get(
          url,
          headers: {
            'User-Agent': 'PocketPantry/1.0 (https://github.com/SergeChaanine/SergeChaanine-GIN528-Final)',
          },
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 404) return null;
    if (response.statusCode != 200) {
      throw http.ClientException('Product lookup failed', url);
    }

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Unexpected product response');
    }
    if (data['status'] == 0) return null;
    final product = data['product'];
    if (product is! Map<String, dynamic>) return null;
    final name = product['product_name'];
    return name is String && name.trim().isNotEmpty ? name.trim() : null;
  } finally {
    if (client == null) connection.close();
  }
}
