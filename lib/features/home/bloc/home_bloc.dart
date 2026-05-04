import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/product.dart';
import '../../../domain/repositories/cart_repository.dart';
import '../../../domain/repositories/product_search_repository.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({
    required ProductSearchRepository productSearchRepository,
    required CartRepository cartRepository,
  })  : _productSearchRepository = productSearchRepository,
        _cartRepository = cartRepository,
        super(const HomeState()) {
    on<HomeSearchQueryChanged>(_onQueryChanged);
    on<HomeSearchSubmitted>(_onSubmitted);
    on<HomeLoadMoreRequested>(_onLoadMore);
    on<HomeSuggestionSelected>(_onSuggestionSelected);
    on<HomeAddToCartRequested>(_onAddToCart);
  }

  final ProductSearchRepository _productSearchRepository;
  final CartRepository _cartRepository;

  void _onQueryChanged(
    HomeSearchQueryChanged event,
    Emitter<HomeState> emit,
  ) {
    emit(state.copyWith(searchQuery: event.query));
  }

  Future<void> _onSubmitted(
    HomeSearchSubmitted event,
    Emitter<HomeState> emit,
  ) async {
    final term = state.searchQuery.trim();
    if (term.isEmpty) {
      emit(
        state.copyWith(
          status: HomeStatus.initial,
          products: const [],
          hasMore: false,
          page: 1,
          activeSearchTerm: '',
          errorMessage: null,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: HomeStatus.loading,
        activeSearchTerm: term,
        page: 1,
        errorMessage: null,
        products: const [],
        hasMore: false,
      ),
    );

    try {
      final page = await _productSearchRepository.search(
        query: term,
        page: 1,
      );
      emit(
        state.copyWith(
          status: HomeStatus.success,
          products: page.items,
          hasMore: page.hasMore,
          page: page.currentPage,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          errorMessage: e.toString(),
          products: const [],
          hasMore: false,
        ),
      );
    }
  }

  Future<void> _onLoadMore(
    HomeLoadMoreRequested event,
    Emitter<HomeState> emit,
  ) async {
    final term = state.activeSearchTerm;
    if (term.isEmpty ||
        !state.hasMore ||
        state.status == HomeStatus.loading ||
        state.status == HomeStatus.loadingMore) {
      return;
    }

    emit(state.copyWith(status: HomeStatus.loadingMore));

    final nextPage = state.page + 1;
    try {
      final page = await _productSearchRepository.search(
        query: term,
        page: nextPage,
      );
      emit(
        state.copyWith(
          status: HomeStatus.success,
          products: [...state.products, ...page.items],
          hasMore: page.hasMore,
          page: page.currentPage,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onSuggestionSelected(
    HomeSuggestionSelected event,
    Emitter<HomeState> emit,
  ) {
    emit(state.copyWith(searchQuery: event.suggestion));
    add(const HomeSearchSubmitted());
  }

  Future<void> _onAddToCart(
    HomeAddToCartRequested event,
    Emitter<HomeState> emit,
  ) async {
    final id = event.product.id;
    if (state.addingToCartIds.contains(id)) return;

    emit(state.copyWith(addingToCartIds: {...state.addingToCartIds, id}));

    try {
      await _cartRepository.addProduct(event.product);
      emit(
        state.copyWith(
          addingToCartIds: state.addingToCartIds.where((e) => e != id).toSet(),
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          addingToCartIds: state.addingToCartIds.where((e) => e != id).toSet(),
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
