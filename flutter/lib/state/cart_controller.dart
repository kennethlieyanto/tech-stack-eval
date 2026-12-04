import 'package:flutter/foundation.dart';

import '../models/restaurant.dart';

class CartLine {
  CartLine({required this.item, this.quantity = 1});

  final MenuItem item;
  int quantity;

  double get lineTotal => item.price * quantity;
}

class CartController extends ChangeNotifier {
  final List<CartLine> _lines = [];

  int? restaurantId;
  String? restaurantName;

  List<CartLine> get lines => List.unmodifiable(_lines);

  bool get isEmpty => _lines.isEmpty;

  bool get hasItems => _lines.isNotEmpty;

  int get totalItems => _lines.fold(0, (total, line) => total + line.quantity);

  double get subtotal =>
      _lines.fold(0, (total, line) => total + line.lineTotal);

  bool belongsTo(int id) => restaurantId == null || restaurantId == id;

  void add(RestaurantDetail restaurant, MenuItem item) {
    if (restaurantId != null && restaurantId != restaurant.id) {
      _clear(notify: false);
    }

    restaurantId = restaurant.id;
    restaurantName = restaurant.name;

    CartLine? existing;
    for (final line in _lines) {
      if (line.item.id == item.id) {
        existing = line;
        break;
      }
    }
    if (existing == null) {
      _lines.add(CartLine(item: item));
    } else {
      existing.quantity++;
    }

    notifyListeners();
  }

  void increment(CartLine line) {
    line.quantity++;
    notifyListeners();
  }

  void decrement(CartLine line) {
    line.quantity--;
    if (line.quantity <= 0) {
      _lines.remove(line);
    }
    if (_lines.isEmpty) {
      restaurantId = null;
      restaurantName = null;
    }
    notifyListeners();
  }

  void remove(CartLine line) {
    _lines.remove(line);
    if (_lines.isEmpty) {
      restaurantId = null;
      restaurantName = null;
    }
    notifyListeners();
  }

  void clear() => _clear(notify: true);

  void _clear({required bool notify}) {
    _lines.clear();
    restaurantId = null;
    restaurantName = null;
    if (notify) {
      notifyListeners();
    }
  }
}
