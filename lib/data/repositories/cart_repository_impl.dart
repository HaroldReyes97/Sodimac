import 'dart:isolate';

import '../../domain/entities/product.dart';
import '../../domain/repositories/cart_repository.dart';
import '../local/app_database.dart';

class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl({required AppDatabase database}) : _db = database;

  final AppDatabase _db;

  @override
  Future<void> addProduct(Product product) async {
    await Isolate.run(() {
      var acc = 0;
      for (var i = 0; i < 800000; i++) {
        acc += i % 17;
      }
      return acc;
    });
    await _db.upsertCartItem(
      productId: product.id,
      displayName: product.displayName,
      unitPrice: product.price,
      imageUrl: product.imageUrl,
    );
  }
}
