import '../entities/product_search_page.dart';

abstract interface class ProductSearchRepository {
  Future<ProductSearchPage> search({
    required String query,
    required int page,
  });
}
