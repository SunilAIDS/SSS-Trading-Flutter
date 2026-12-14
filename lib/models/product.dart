class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final double? originalPrice;
  final String category;
  final String? subcategory;
  final String? zariType;
  final String? imageUrl;
  final int featured;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.originalPrice,
    required this.category,
    this.subcategory,
    this.zariType,
    this.imageUrl,
    this.featured = 0,
  });

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id'].toString(),
        name: j['name']?.toString() ?? 'Untitled',
        description: j['description']?.toString() ?? '',
        price: (j['price'] as num?)?.toDouble() ?? 0,
        originalPrice: (j['original_price'] as num?)?.toDouble(),
        category: j['category']?.toString() ?? '',
        subcategory: j['subcategory']?.toString(),
        zariType: j['zari_type']?.toString(),
        imageUrl: j['image_url']?.toString(),
        featured: (j['featured'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'original_price': originalPrice,
        'category': category,
        'subcategory': subcategory,
        'zari_type': zariType,
        'image_url': imageUrl,
        'featured': featured,
      };

  int get discountPercent => originalPrice != null && originalPrice! > price
      ? (((originalPrice! - price) / originalPrice!) * 100).round()
      : 0;

  bool get isBridalPick => featured == 1;
}
