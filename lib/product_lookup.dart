import 'dart:convert';

import 'package:http/http.dart' as http;

/// Fetches the name for a barcode. A missing product or name returns null.
/// Request and response errors can reach the form as exceptions.
Future<String?> lookupProductName(String barcode, {http.Client? client}) async {
  final url = Uri(
    scheme: 'https',
    host: 'world.openfoodfacts.org',
    pathSegments: ['api', 'v2', 'product', '$barcode.json'],
    queryParameters: {'fields': 'product_name'},
  );
  // Tests can pass a fake client to supply responses without internet access.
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

    // Decode the response as UTF-8 to preserve accents in product names.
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
    // Close only the client created here. The caller owns any supplied client.
    if (client == null) connection.close();
  }
}
