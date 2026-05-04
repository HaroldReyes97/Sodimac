import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:sodimac/domain/entities/product.dart';
import 'package:sodimac/domain/entities/product_search_page.dart';
import 'package:sodimac/domain/repositories/cart_repository.dart';
import 'package:sodimac/domain/repositories/product_search_repository.dart';
import 'package:sodimac/features/home/bloc/home_bloc.dart';

class _MockProductSearch extends Mock implements ProductSearchRepository {}

class _MockCart extends Mock implements CartRepository {}

void main() {
  late _MockProductSearch productSearch;
  late _MockCart cart;

  setUp(() {
    productSearch = _MockProductSearch();
    cart = _MockCart();
    registerFallbackValue(
      const Product(id: 'x', displayName: 'x', price: 1),
    );
  });

  blocTest<HomeBloc, HomeState>(
    'búsqueda exitosa',
    build: () {
      when(
        () => productSearch.search(query: any(named: 'query'), page: any(named: 'page')),
      ).thenAnswer(
        (_) async => const ProductSearchPage(
          items: [
            Product(
              id: '1',
              displayName: 'Taladro',
              price: 99000,
              imageUrl: 'https://example.com/a.jpg',
            ),
          ],
          hasMore: false,
          currentPage: 1,
        ),
      );
      return HomeBloc(
        productSearchRepository: productSearch,
        cartRepository: cart,
      );
    },
    act: (bloc) => bloc
      ..add(const HomeSearchQueryChanged('Taladros'))
      ..add(const HomeSearchSubmitted()),
    expect: () => [
      const HomeState(searchQuery: 'Taladros'),
      const HomeState(
        searchQuery: 'Taladros',
        status: HomeStatus.loading,
        activeSearchTerm: 'Taladros',
        page: 1,
        products: [],
        hasMore: false,
      ),
      const HomeState(
        searchQuery: 'Taladros',
        status: HomeStatus.success,
        activeSearchTerm: 'Taladros',
        products: [
          Product(
            id: '1',
            displayName: 'Taladro',
            price: 99000,
            imageUrl: 'https://example.com/a.jpg',
          ),
        ],
        hasMore: false,
        page: 1,
      ),
    ],
  );

  blocTest<HomeBloc, HomeState>(
    'búsqueda con error',
    build: () {
      when(
        () => productSearch.search(query: any(named: 'query'), page: any(named: 'page')),
      ).thenThrow(Exception('red'));
      return HomeBloc(
        productSearchRepository: productSearch,
        cartRepository: cart,
      );
    },
    act: (bloc) => bloc
      ..add(const HomeSearchQueryChanged('x'))
      ..add(const HomeSearchSubmitted()),
    expect: () => [
      const HomeState(searchQuery: 'x'),
      const HomeState(
        searchQuery: 'x',
        status: HomeStatus.loading,
        activeSearchTerm: 'x',
        page: 1,
        products: [],
        hasMore: false,
      ),
      predicate<HomeState>(
        (s) =>
            s.status == HomeStatus.failure &&
            s.products.isEmpty &&
            (s.errorMessage?.contains('Exception') ?? false),
      ),
    ],
  );

  blocTest<HomeBloc, HomeState>(
    'agregar al carrito con error',
    build: () {
      when(
        () => productSearch.search(query: any(named: 'query'), page: any(named: 'page')),
      ).thenAnswer(
        (_) async => const ProductSearchPage(
          items: [Product(id: '1', displayName: 'P', price: 1)],
          hasMore: false,
          currentPage: 1,
        ),
      );
      when(() => cart.addProduct(any())).thenThrow(Exception('db'));
      return HomeBloc(
        productSearchRepository: productSearch,
        cartRepository: cart,
      );
    },
    act: (bloc) => bloc
      ..add(const HomeSearchQueryChanged('a'))
      ..add(const HomeSearchSubmitted())
      ..add(
        const HomeAddToCartRequested(Product(id: '1', displayName: 'P', price: 1)),
      ),
    expect: () => [
      const HomeState(searchQuery: 'a'),
      const HomeState(
        searchQuery: 'a',
        status: HomeStatus.loading,
        activeSearchTerm: 'a',
        page: 1,
        products: [],
        hasMore: false,
      ),
      const HomeState(
        searchQuery: 'a',
        status: HomeStatus.success,
        activeSearchTerm: 'a',
        products: [Product(id: '1', displayName: 'P', price: 1)],
        hasMore: false,
        page: 1,
      ),
      predicate<HomeState>(
        (s) => s.addingToCartIds.contains('1') && s.products.length == 1,
      ),
      predicate<HomeState>(
        (s) =>
            s.addingToCartIds.isEmpty &&
            (s.errorMessage?.contains('Exception') ?? false),
      ),
    ],
  );
}
