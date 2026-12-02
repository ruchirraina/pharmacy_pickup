/// Clean domain representation of an over-the-counter pharmacy product.
class Product {
  const Product({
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

  String localizedName(String languageCode) =>
      languageCode == 'hi' ? nameHi : name;

  String localizedCategory(String languageCode) =>
      languageCode == 'hi' ? categoryHi : category;

  String localizedDescription(String languageCode) =>
      languageCode == 'hi' ? descriptionHi : description;

  Product copyWith({
    String? id,
    String? name,
    String? nameHi,
    String? category,
    String? categoryHi,
    String? description,
    String? descriptionHi,
    double? priceInr,
    String? packSize,
    bool? inStock,
    String? iconName,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      nameHi: nameHi ?? this.nameHi,
      category: category ?? this.category,
      categoryHi: categoryHi ?? this.categoryHi,
      description: description ?? this.description,
      descriptionHi: descriptionHi ?? this.descriptionHi,
      priceInr: priceInr ?? this.priceInr,
      packSize: packSize ?? this.packSize,
      inStock: inStock ?? this.inStock,
      iconName: iconName ?? this.iconName,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Product &&
        other.id == id &&
        other.name == name &&
        other.nameHi == nameHi &&
        other.category == category &&
        other.categoryHi == categoryHi &&
        other.description == description &&
        other.descriptionHi == descriptionHi &&
        other.priceInr == priceInr &&
        other.packSize == packSize &&
        other.inStock == inStock &&
        other.iconName == iconName;
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        nameHi,
        category,
        categoryHi,
        description,
        descriptionHi,
        priceInr,
        packSize,
        inStock,
        iconName,
      );
}
