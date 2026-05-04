part of 'home_bloc.dart';

enum HomeStatus { initial, loading, loadingMore, success, failure }

const Object _copyUnset = Object();

final class HomeState extends Equatable {
  const HomeState({
    this.searchQuery = '',
    this.activeSearchTerm = '',
    this.products = const [],
    this.status = HomeStatus.initial,
    this.page = 1,
    this.hasMore = false,
    this.errorMessage,
    this.addingToCartIds = const {},
  });

  final String searchQuery;
  final String activeSearchTerm;
  final List<Product> products;
  final HomeStatus status;
  final int page;
  final bool hasMore;
  final String? errorMessage;
  final Set<String> addingToCartIds;

  HomeState copyWith({
    String? searchQuery,
    String? activeSearchTerm,
    List<Product>? products,
    HomeStatus? status,
    int? page,
    bool? hasMore,
    Object? errorMessage = _copyUnset,
    Set<String>? addingToCartIds,
  }) {
    return HomeState(
      searchQuery: searchQuery ?? this.searchQuery,
      activeSearchTerm: activeSearchTerm ?? this.activeSearchTerm,
      products: products ?? this.products,
      status: status ?? this.status,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: identical(errorMessage, _copyUnset)
          ? this.errorMessage
          : errorMessage as String?,
      addingToCartIds: addingToCartIds ?? this.addingToCartIds,
    );
  }

  @override
  List<Object?> get props => [
        searchQuery,
        activeSearchTerm,
        products,
        status,
        page,
        hasMore,
        errorMessage,
        addingToCartIds,
      ];
}
