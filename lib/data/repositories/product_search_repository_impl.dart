import '../../domain/entities/product_search_page.dart';
import '../../domain/repositories/product_search_repository.dart';
import '../remote/search_remote_data_source.dart';

class ProductSearchRepositoryImpl implements ProductSearchRepository {
  ProductSearchRepositoryImpl({required SearchRemoteDataSource remote})
      : _remote = remote;

  final SearchRemoteDataSource _remote;

  @override
  Future<ProductSearchPage> search({
    required String query,
    required int page,
  }) {
    return _remote.fetchPage(query: query, page: page);
  }
}
