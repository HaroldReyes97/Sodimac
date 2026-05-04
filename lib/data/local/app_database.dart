import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class CartItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get productId => text().unique()();
  TextColumn get displayName => text()();
  RealColumn get unitPrice => real()();
  TextColumn get imageUrl => text().nullable()();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
}

@DriftDatabase(tables: [CartItems])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  Future<void> upsertCartItem({
    required String productId,
    required String displayName,
    required double unitPrice,
    String? imageUrl,
  }) async {
    final existing = await (select(cartItems)
          ..where((t) => t.productId.equals(productId)))
        .getSingleOrNull();

    if (existing == null) {
      await into(cartItems).insert(
        CartItemsCompanion.insert(
          productId: productId,
          displayName: displayName,
          unitPrice: unitPrice,
          imageUrl: Value(imageUrl),
        ),
      );
      return;
    }

    await (update(cartItems)..where((t) => t.productId.equals(productId)))
        .write(
      CartItemsCompanion(
        quantity: Value(existing.quantity + 1),
        displayName: Value(displayName),
        unitPrice: Value(unitPrice),
        imageUrl: Value(imageUrl),
      ),
    );
  }

  Future<List<CartItem>> allCartItems() => select(cartItems).get();

  Stream<List<CartItem>> watchCartItems() => select(cartItems).watch();

  Future<void> clearCart() => delete(cartItems).go();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, 'app.db'));
    return NativeDatabase.createInBackground(file);
  });
}
