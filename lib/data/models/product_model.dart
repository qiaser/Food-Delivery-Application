class ProductModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final double? discountPrice;
  final String imageUrl;
  final String categoryId;
  final String categoryName;
  final double rating;
  final int reviewCount;
  final bool isAvailable;
  final bool isFeatured;
  final bool isPopular;
  final List<String> tags;
  final int prepTimeMinutes;
  final int calories;
  final List<String> ingredients;
  final String restaurantId;
  final String restaurantName;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.discountPrice,
    required this.imageUrl,
    required this.categoryId,
    required this.categoryName,
    required this.rating,
    required this.reviewCount,
    required this.isAvailable,
    this.isFeatured = false,
    this.isPopular = false,
    this.tags = const [],
    required this.prepTimeMinutes,
    required this.calories,
    this.ingredients = const [],
    required this.restaurantId,
    required this.restaurantName,
  });

  double get effectivePrice => discountPrice ?? price;
  bool get hasDiscount => discountPrice != null && discountPrice! < price;
  double get discountPercent =>
      hasDiscount ? ((price - discountPrice!) / price * 100) : 0;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      discountPrice: json['discountPrice']?.toDouble(),
      imageUrl: json['imageUrl'] ?? '',
      categoryId: json['categoryId'] ?? '',
      categoryName: json['categoryName'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      reviewCount: json['reviewCount'] ?? 0,
      isAvailable: json['isAvailable'] ?? true,
      isFeatured: json['isFeatured'] ?? false,
      isPopular: json['isPopular'] ?? false,
      tags: List<String>.from(json['tags'] ?? []),
      prepTimeMinutes: json['prepTimeMinutes'] ?? 20,
      calories: json['calories'] ?? 0,
      ingredients: List<String>.from(json['ingredients'] ?? []),
      restaurantId: json['restaurantId'] ?? '',
      restaurantName: json['restaurantName'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'discountPrice': discountPrice,
      'imageUrl': imageUrl,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'rating': rating,
      'reviewCount': reviewCount,
      'isAvailable': isAvailable,
      'isFeatured': isFeatured,
      'isPopular': isPopular,
      'tags': tags,
      'prepTimeMinutes': prepTimeMinutes,
      'calories': calories,
      'ingredients': ingredients,
      'restaurantId': restaurantId,
      'restaurantName': restaurantName,
    };
  }
}

class CategoryModel {
  final String id;
  final String name;
  final String imageUrl;
  final String emoji;
  final int itemCount;

  CategoryModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.emoji,
    required this.itemCount,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      emoji: json['emoji'] ?? '🍽️',
      itemCount: json['itemCount'] ?? 0,
    );
  }
}
