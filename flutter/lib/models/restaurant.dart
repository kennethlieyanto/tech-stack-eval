class Restaurant {
  const Restaurant({
    required this.id,
    required this.name,
    required this.description,
    required this.cuisine,
    required this.address,
    required this.phone,
    required this.imageUrl,
    required this.rating,
    required this.isOpen,
    required this.menuItemCount,
  });

  final int id;
  final String name;
  final String? description;
  final String cuisine;
  final String address;
  final String? phone;
  final String? imageUrl;
  final double rating;
  final bool isOpen;
  final int menuItemCount;

  factory Restaurant.fromJson(Map<String, dynamic> json) => Restaurant(
        id: json['id'] as int,
        name: json['name'] as String,
        description: json['description'] as String?,
        cuisine: json['cuisine'] as String,
        address: json['address'] as String,
        phone: json['phone'] as String?,
        imageUrl: json['imageUrl'] as String?,
        rating: (json['rating'] as num).toDouble(),
        isOpen: json['isOpen'] as bool,
        menuItemCount: json['menuItemCount'] as int,
      );
}

class RestaurantDetail {
  const RestaurantDetail({
    required this.id,
    required this.name,
    required this.description,
    required this.cuisine,
    required this.address,
    required this.phone,
    required this.imageUrl,
    required this.rating,
    required this.isOpen,
    required this.menuItems,
  });

  final int id;
  final String name;
  final String? description;
  final String cuisine;
  final String address;
  final String? phone;
  final String? imageUrl;
  final double rating;
  final bool isOpen;
  final List<MenuItem> menuItems;

  factory RestaurantDetail.fromJson(Map<String, dynamic> json) =>
      RestaurantDetail(
        id: json['id'] as int,
        name: json['name'] as String,
        description: json['description'] as String?,
        cuisine: json['cuisine'] as String,
        address: json['address'] as String,
        phone: json['phone'] as String?,
        imageUrl: json['imageUrl'] as String?,
        rating: (json['rating'] as num).toDouble(),
        isOpen: json['isOpen'] as bool,
        menuItems: (json['menuItems'] as List<dynamic>? ?? const [])
            .map((item) => MenuItem.fromJson(item as Map<String, dynamic>))
            .toList(growable: false),
      );
}

class MenuItem {
  const MenuItem({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.imageUrl,
    required this.isAvailable,
  });

  final int id;
  final int restaurantId;
  final String name;
  final String? description;
  final String category;
  final double price;
  final String? imageUrl;
  final bool isAvailable;

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json['id'] as int,
        restaurantId: json['restaurantId'] as int,
        name: json['name'] as String,
        description: json['description'] as String?,
        category: json['category'] as String,
        price: (json['price'] as num).toDouble(),
        imageUrl: json['imageUrl'] as String?,
        isAvailable: json['isAvailable'] as bool,
      );
}
