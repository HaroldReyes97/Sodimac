import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/search_suggestions.dart';
import '../../../data/local/app_database.dart';
import '../../cart/view/cart_page.dart';
import '../bloc/home_bloc.dart';
import '../widgets/product_tile.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 320) {
      context.read<HomeBloc>().add(const HomeLoadMoreRequested());
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HomeBloc, HomeState>(
      listenWhen: (p, c) => p.errorMessage != c.errorMessage,
      listener: (context, state) {
        if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        final suggestions = filterSuggestions(state.searchQuery);
        final suggestionHeight = suggestions.isEmpty
            ? 0.0
            : math.min(240.0, suggestions.length * 48.0);

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 12,
            title: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Buscar productos',
                filled: true,
                fillColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    FocusScope.of(context).unfocus();
                    context.read<HomeBloc>().add(const HomeSearchSubmitted());
                  },
                ),
              ),
              onChanged: (v) =>
                  context.read<HomeBloc>().add(HomeSearchQueryChanged(v)),
              onSubmitted: (_) {
                FocusScope.of(context).unfocus();
                context.read<HomeBloc>().add(const HomeSearchSubmitted());
              },
            ),
            bottom: suggestionHeight > 0
                ? PreferredSize(
                    preferredSize: Size.fromHeight(suggestionHeight),
                    child: Material(
                      color: Theme.of(context).colorScheme.surface,
                      elevation: 1,
                      child: ListView(
                        shrinkWrap: true,
                        physics: const ClampingScrollPhysics(),
                        children: suggestions
                            .map(
                              (s) => ListTile(
                                dense: true,
                                title: Text(s),
                                onTap: () {
                                  _searchController.text = s;
                                  _searchController.selection =
                                      TextSelection.collapsed(offset: s.length);
                                  FocusScope.of(context).unfocus();
                                  context.read<HomeBloc>().add(
                                    HomeSuggestionSelected(s),
                                  );
                                },
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  )
                : null,
          ),
          body: _HomeBody(scrollController: _scrollController, state: state),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              final db = context.read<AppDatabase>();
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => CartPage(database: db)));
            },
            icon: const Icon(Icons.shopping_cart_outlined),
            label: const Text('Ir al carrito'),
          ),
        );
      },
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({required this.scrollController, required this.state});

  final ScrollController scrollController;
  final HomeState state;

  @override
  Widget build(BuildContext context) {
    if (state.status == HomeStatus.loading && state.products.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Buscando…',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    if (state.status == HomeStatus.failure && state.products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            state.errorMessage ?? 'No se pudo cargar',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (state.products.isEmpty) {
      return Center(
        child: Text(
          state.activeSearchTerm.isEmpty
              ? 'Escribe un término.'
              : 'Sin resultados para "${state.activeSearchTerm}".',
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount:
          state.products.length +
          (state.status == HomeStatus.loadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= state.products.length) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final product = state.products[index];
        return ProductTile(
          product: product,
          isAdding: state.addingToCartIds.contains(product.id),
          onAddToCart: () =>
              context.read<HomeBloc>().add(HomeAddToCartRequested(product)),
        );
      },
    );
  }
}
