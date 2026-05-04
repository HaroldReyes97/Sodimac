import 'dart:math' as math;

import 'package:dio/dio.dart';

import '../../core/constants/api_constants.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_search_page.dart';
import 'category_ld_json_product_parser.dart';
import 'search_response_mapper.dart';

class SearchRemoteDataSource {
  SearchRemoteDataSource({
    required Dio dio,
    SearchResponseMapper? mapper,
    CategoryLdJsonProductParser? categoryParser,
  })  : _dio = dio,
        _mapper = mapper ?? SearchResponseMapper(),
        _categoryParser = categoryParser ?? CategoryLdJsonProductParser();

  final Dio _dio;
  final SearchResponseMapper _mapper;
  final CategoryLdJsonProductParser _categoryParser;

  static const int _pageSize = 10;

  final Map<String, List<Product>> _productsByQuery = {};

  Future<ProductSearchPage> fetchPage({
    required String query,
    required int page,
  }) async {
    final normalized = _normalizeQuery(query);
    if (normalized.isEmpty) {
      return const ProductSearchPage(
        items: [],
        hasMore: false,
        currentPage: 1,
      );
    }

    if (!_productsByQuery.containsKey(normalized)) {
      _productsByQuery[normalized] = await _downloadFullProductList(normalized);
    }

    if (page < 1) {
      return ProductSearchPage(
        items: const [],
        hasMore: false,
        currentPage: page,
      );
    }

    final full = _productsByQuery[normalized] ?? const [];
    final start = (page - 1) * _pageSize;
    if (start >= full.length) {
      return ProductSearchPage(
        items: const [],
        hasMore: false,
        currentPage: page,
      );
    }

    final end = math.min(start + _pageSize, full.length);
    final slice = full.sublist(start, end);
    final hasMore = end < full.length;

    return ProductSearchPage(
      items: slice,
      hasMore: hasMore,
      currentPage: page,
    );
  }

  Future<List<Product>> _downloadFullProductList(String trimmed) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.searchBasePath,
      queryParameters: <String, dynamic>{
        'priceGroup': ApiConstants.priceGroup,
        'q': trimmed,
        'currentpage': 1,
      },
    );

    final data = response.data;
    if (data == null) return const [];

    final parsed = _mapper.parse(data);
    if (parsed.products.isNotEmpty) {
      return List<Product>.from(parsed.products);
    }

    final redirect = parsed.redirectUrl;
    if (redirect == null || redirect.isEmpty) {
      return const [];
    }

    final html = await _fetchHtml(redirect);
    return _categoryParser.parse(html);
  }

  String _normalizeQuery(String query) {
    return query.trim().toLowerCase();
  }

  Future<String> _fetchHtml(String url) async {
    final response = await _dio.get<String>(
      url,
      options: Options(
        responseType: ResponseType.plain,
        headers: const {
          'Accept': 'text/html,application/xhtml+xml',
        },
      ),
    );
    return response.data ?? '';
  }
}
