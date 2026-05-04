import 'package:equatable/equatable.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.displayName,
    required this.price,
    this.imageUrl,
  });

  final String id;
  final String displayName;
  final double price;
  final String? imageUrl;

  @override
  List<Object?> get props => [id, displayName, price, imageUrl];
}
