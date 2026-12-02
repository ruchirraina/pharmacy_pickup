import '../../domain/models/cart_item.dart';
import 'product_dto.dart';

/// Data transfer object for cart line-item JSON serialization.
class CartItemDto {
  const CartItemDto({
    required this.product,
    required this.quantity,
  });

  final ProductDto product;
  final int quantity;

  factory CartItemDto.fromJson(Map<String, dynamic> json) {
    return CartItemDto(
      product: ProductDto.fromJson(json['product'] as Map<String, dynamic>),
      quantity: (json['quantity'] as num).toInt(),
    );
  }

  factory CartItemDto.fromDomain(CartItem item) {
    return CartItemDto(
      product: ProductDto.fromDomain(item.product),
      quantity: item.quantity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
    };
  }

  CartItem toDomain() {
    return CartItem(
      product: product.toDomain(),
      quantity: quantity,
    );
  }
}
