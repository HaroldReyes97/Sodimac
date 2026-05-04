part of 'home_bloc.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

final class HomeSearchQueryChanged extends HomeEvent {
  const HomeSearchQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class HomeSearchSubmitted extends HomeEvent {
  const HomeSearchSubmitted();
}

final class HomeLoadMoreRequested extends HomeEvent {
  const HomeLoadMoreRequested();
}

final class HomeSuggestionSelected extends HomeEvent {
  const HomeSuggestionSelected(this.suggestion);

  final String suggestion;

  @override
  List<Object?> get props => [suggestion];
}

final class HomeAddToCartRequested extends HomeEvent {
  const HomeAddToCartRequested(this.product);

  final Product product;

  @override
  List<Object?> get props => [product];
}
