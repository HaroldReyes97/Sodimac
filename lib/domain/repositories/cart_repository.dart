import '../entities/product.dart';

abstract interface class CartRepository {
  Future<void> addProduct(Product product);
}
