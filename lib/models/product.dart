class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final int rating;
  final String imageUrl;
  final bool isAvailable;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.rating,
    required this.imageUrl,
    required this.isAvailable,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'] as String,
      name: json['name'] as String,
      description: (json['description'] as String?) ?? '',
      price: (json['price'] as num).toDouble(),
      category: (json['category'] as String?) ?? 'Divers',
      rating: ((json['rating'] as num?) ?? 5).round(),
      imageUrl: json['imageUrl'] as String,
      isAvailable: (json['isAvailable'] as bool?) ?? true,
    );
  }
}
