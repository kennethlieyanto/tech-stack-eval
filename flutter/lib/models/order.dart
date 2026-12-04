class Order {
  const Order({
    required this.id,
    required this.restaurantId,
    required this.restaurantName,
    required this.customerName,
    required this.tableNumber,
    required this.status,
    required this.notes,
    required this.itemCount,
    required this.total,
    required this.createdAt,
    required this.items,
  });

  final int id;
  final int restaurantId;
  final String restaurantName;
  final String customerName;
  final int? tableNumber;
  final String status;
  final String? notes;
  final int itemCount;
  final double total;
  final DateTime createdAt;
  final List<OrderItem> items;

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as int,
        restaurantId: json['restaurantId'] as int,
        restaurantName: json['restaurantName'] as String,
        customerName: json['customerName'] as String,
        tableNumber: json['tableNumber'] as int?,
        status: json['status'] as String,
        notes: json['notes'] as String?,
        itemCount: json['itemCount'] as int,
        total: (json['total'] as num).toDouble(),
        createdAt: DateTime.parse(json['createdAt'] as String),
        items: (json['items'] as List<dynamic>? ?? const [])
            .map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
            .toList(growable: false),
      );
}

class OrderItem {
  const OrderItem({
    required this.id,
    required this.menuItemId,
    required this.itemName,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });

  final int id;
  final int menuItemId;
  final String itemName;
  final int quantity;
  final double unitPrice;
  final double lineTotal;

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        id: json['id'] as int,
        menuItemId: json['menuItemId'] as int,
        itemName: json['itemName'] as String,
        quantity: json['quantity'] as int,
        unitPrice: (json['unitPrice'] as num).toDouble(),
        lineTotal: (json['lineTotal'] as num).toDouble(),
      );
}

class CreateOrderRequest {
  const CreateOrderRequest({
    required this.restaurantId,
    required this.customerName,
    required this.tableNumber,
    required this.notes,
    required this.items,
  });

  final int restaurantId;
  final String customerName;
  final int? tableNumber;
  final String? notes;
  final List<CreateOrderItem> items;

  Map<String, dynamic> toJson() => {
        'restaurantId': restaurantId,
        'customerName': customerName,
        'tableNumber': tableNumber,
        'notes': notes,
        'items': items.map((item) => item.toJson()).toList(growable: false),
      };
}

class CreateOrderItem {
  const CreateOrderItem({required this.menuItemId, required this.quantity});

  final int menuItemId;
  final int quantity;

  Map<String, dynamic> toJson() => {
        'menuItemId': menuItemId,
        'quantity': quantity,
      };
}
