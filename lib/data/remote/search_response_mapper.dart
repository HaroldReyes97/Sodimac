import '../../domain/entities/product.dart';

const int _pageSizeHint = 10;

class SearchResponseMapper {
  ProductSearchParseResult parse(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      return const ProductSearchParseResult(products: [], hasMore: false);
    }

    final redirect = data['redirectUrl'];
    final rawResults = data['results'];
    if (redirect != null &&
        (rawResults == null || (rawResults is List && rawResults.isEmpty))) {
      final url = redirect is String ? redirect : redirect.toString();
      return ProductSearchParseResult(
        products: const [],
        hasMore: false,
        redirectUrl: url,
      );
    }

    if (rawResults is! List) {
      return const ProductSearchParseResult(products: [], hasMore: false);
    }

    final products = <Product>[];
    for (final item in rawResults) {
      if (item is! Map<String, dynamic>) continue;
      final p = _mapProduct(item);
      if (p != null) products.add(p);
    }

    final hasMore = products.length >= _pageSizeHint;
    return ProductSearchParseResult(products: products, hasMore: hasMore);
  }

  Product? _mapProduct(Map<String, dynamic> m) {
    final id = _readId(m);
    if (id == null || id.isEmpty) return null;

    final name = m['displayName'] as String?;
    if (name == null || name.isEmpty) return null;

    final price = _readNormalPrice(m['prices']);
    if (price == null) return null;

    final image = _firstImage(m['mediaUrls']);
    return Product(
      id: id,
      displayName: name,
      price: price,
      imageUrl: image,
    );
  }

  String? _readId(Map<String, dynamic> m) {
    final candidates = ['id', 'productId', 'sku', 'code'];
    for (final key in candidates) {
      final v = m[key];
      if (v == null) continue;
      if (v is String && v.isNotEmpty) return v;
      if (v is num) return v.toString();
    }
    return null;
  }

  double? _readNormalPrice(dynamic prices) {
    if (prices is! List) return null;
    for (final p in prices) {
      if (p is! Map<String, dynamic>) continue;
      if (p['type']?.toString() != 'NORMAL') continue;
      final amount = p['price'] ?? p['value'] ?? p['amount'];
      if (amount is num) return amount.toDouble();
      if (amount is String) return double.tryParse(amount);
    }
    return null;
  }

  String? _firstImage(dynamic media) {
    if (media is List && media.isNotEmpty) {
      final first = media.first;
      if (first is String) return first;
      if (first is Map<String, dynamic>) {
        return first['url'] as String? ?? first['uri'] as String?;
      }
    }
    return null;
  }
}

class ProductSearchParseResult {
  const ProductSearchParseResult({
    required this.products,
    required this.hasMore,
    this.redirectUrl,
  });

  final List<Product> products;
  final bool hasMore;
  final String? redirectUrl;
}
