import 'dart:convert';

import 'package:html/parser.dart' as html_parser;

import '../../domain/entities/product.dart';

class CategoryLdJsonProductParser {
  List<Product> parse(String html) {
    final doc = html_parser.parse(html);
    for (final node in doc.querySelectorAll('script[type="application/ld+json"]')) {
      final raw = node.text.trim();
      if (!raw.contains('itemOffered')) continue;
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final list = _productsFromWebPageSchema(decoded);
          if (list.isNotEmpty) return list;
        }
      } on FormatException {
        continue;
      }
    }
    return const [];
  }

  List<Product> _productsFromWebPageSchema(Map<String, dynamic> root) {
    final mainEntity = root['mainEntity'];
    if (mainEntity is! Map<String, dynamic>) return const [];

    final offers = mainEntity['offers'];
    if (offers is! Map<String, dynamic>) return const [];

    final offered = offers['itemOffered'];
    final List<dynamic> list;
    if (offered is List) {
      list = offered;
    } else if (offered is Map<String, dynamic>) {
      list = [offered];
    } else {
      return const [];
    }

    final out = <Product>[];
    for (final item in list) {
      if (item is! Map<String, dynamic>) continue;
      if (!_isProduct(item)) continue;
      final p = _mapLdProduct(item);
      if (p != null) out.add(p);
    }
    return out;
  }

  bool _isProduct(Map<String, dynamic> m) {
    final t = m['@type'];
    if (t == 'Product') return true;
    if (t is List && t.contains('Product')) return true;
    return false;
  }

  Product? _mapLdProduct(Map<String, dynamic> m) {
    final id = m['sku']?.toString();
    final name = m['name'] as String?;
    if (id == null || id.isEmpty || name == null || name.isEmpty) return null;

    final offersInner = m['offers'];
    if (offersInner is! Map<String, dynamic>) return null;

    final priceRaw = offersInner['price'];
    final price = priceRaw is num
        ? priceRaw.toDouble()
        : double.tryParse(priceRaw?.toString() ?? '');
    if (price == null) return null;

    final image = m['image'] as String?;
    return Product(
      id: id,
      displayName: name,
      price: price,
      imageUrl: image,
    );
  }
}
