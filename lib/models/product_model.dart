class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final double? discountPrice;
  final String imageBase64;
  final String category;
  final double rating;
  final int reviewCount;
  final bool inStock;
  final List<String> galleryBase64;
  final List<String> sizes;
  final List<String> colors;
  final Map<String, String>? specifications;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.discountPrice,
    required this.imageBase64,
    required this.category,
    required this.rating,
    required this.reviewCount,
    required this.inStock,
    required this.galleryBase64,
    required this.sizes,
    required this.colors,
    this.specifications,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'],
        name: json['name'],
        description: json['description'],
        price: json['price'].toDouble(),
        discountPrice: json['discountPrice']?.toDouble(),
        imageBase64: json['imageBase64'],
        category: json['category'],
        rating: json['rating'].toDouble(),
        reviewCount: json['reviewCount'],
        inStock: json['inStock'],
        galleryBase64: List<String>.from(json['galleryBase64']),
        sizes: List<String>.from(json['sizes']),
        colors: List<String>.from(json['colors']),
        specifications: json['specifications'] != null
            ? Map<String, String>.from(json['specifications'])
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'discountPrice': discountPrice,
        'imageBase64': imageBase64,
        'category': category,
        'rating': rating,
        'reviewCount': reviewCount,
        'inStock': inStock,
        'galleryBase64': galleryBase64,
        'sizes': sizes,
        'colors': colors,
        'specifications': specifications,
      };

  factory Product.fromFirestore(Map<String, dynamic> data, String id) =>
      Product.fromJson({...data, 'id': id});

  Map<String, dynamic> toFirestore() => toJson();
}