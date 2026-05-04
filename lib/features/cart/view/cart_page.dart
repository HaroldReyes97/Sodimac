import 'package:flutter/material.dart';

import '../../../data/local/app_database.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key, required this.database});

  final AppDatabase database;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrito'),
        actions: [
          TextButton(
            onPressed: () async {
              await database.clearCart();
            },
            child: const Text('Vaciar carrito'),
          ),
        ],
      ),
      body: StreamBuilder<List<CartItem>>(
        stream: database.watchCartItems(),
        builder: (context, snapshot) {
          final items = snapshot.data ?? const <CartItem>[];
          if (items.isEmpty) {
            return const Center(
              child: Text('Tu carrito está vacío.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                child: ListTile(
                  title: Text(item.displayName),
                  subtitle: Text(
                    'Cantidad: ${item.quantity}  •  \$ ${item.unitPrice.toStringAsFixed(0)}',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
