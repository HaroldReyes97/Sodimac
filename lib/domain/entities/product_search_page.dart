import 'package:equatable/equatable.dart';

import 'product.dart';

class ProductSearchPage extends Equatable {
  const ProductSearchPage({
    required this.items,
    required this.hasMore,
    required this.currentPage,
  });

  final List<Product> items;
  final bool hasMore;
  final int currentPage;

  @override
  List<Object?> get props => [items, hasMore, currentPage];
}
