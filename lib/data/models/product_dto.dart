import '../../domain/models/product.dart';

/// Data transfer object for OTC product JSON serialization and SQLite storage.
class ProductDto {
  const ProductDto({
    required this.id,
    required this.name,
    required this.nameHi,
    required this.category,
    required this.categoryHi,
    required this.description,
    required this.descriptionHi,
    required this.priceInr,
    required this.packSize,
    required this.inStock,
    required this.iconName,
  });

  final String id;
  final String name;
  final String nameHi;
  final String category;
  final String categoryHi;
  final String description;
  final String descriptionHi;
  final double priceInr;
  final String packSize;
  final bool inStock;
  final String iconName;

  factory ProductDto.fromJson(Map<String, dynamic> json) {
    return ProductDto(
      id: json['id'] as String,
      name: json['name'] as String,
      nameHi: json['name_hi'] as String? ?? json['name'] as String,
      category: json['category'] as String,
      categoryHi: json['category_hi'] as String? ?? json['category'] as String,
      description: json['description'] as String,
      descriptionHi:
          json['description_hi'] as String? ?? json['description'] as String,
      priceInr: (json['price_inr'] as num).toDouble(),
      packSize: json['pack_size'] as String,
      inStock: json['in_stock'] as bool? ?? true,
      iconName: json['icon_name'] as String? ?? 'medication',
    );
  }

  factory ProductDto.fromDomain(Product product) {
    return ProductDto(
      id: product.id,
      name: product.name,
      nameHi: product.nameHi,
      category: product.category,
      categoryHi: product.categoryHi,
      description: product.description,
      descriptionHi: product.descriptionHi,
      priceInr: product.priceInr,
      packSize: product.packSize,
      inStock: product.inStock,
      iconName: product.iconName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'name_hi': nameHi,
      'category': category,
      'category_hi': categoryHi,
      'description': description,
      'description_hi': descriptionHi,
      'price_inr': priceInr,
      'pack_size': packSize,
      'in_stock': inStock,
      'icon_name': iconName,
    };
  }

  Product toDomain() {
    return Product(
      id: id,
      name: name,
      nameHi: nameHi,
      category: category,
      categoryHi: categoryHi,
      description: description,
      descriptionHi: descriptionHi,
      priceInr: priceInr,
      packSize: packSize,
      inStock: inStock,
      iconName: iconName,
    );
  }
}
