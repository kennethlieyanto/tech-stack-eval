import 'package:flutter_test/flutter_test.dart';
import 'package:foodhub_flutter/models/restaurant.dart';
import 'package:foodhub_flutter/state/cart_controller.dart';

RestaurantDetail restaurant(int id, String name) => RestaurantDetail(
      id: id,
      name: name,
      description: 'Description',
      cuisine: 'Cuisine',
      address: 'Address',
      phone: null,
      imageUrl: null,
      rating: 4.5,
      isOpen: true,
      menuItems: const [],
    );

MenuItem item(int id, String name, double price) => MenuItem(
      id: id,
      restaurantId: 1,
      name: name,
      description: 'Description',
      category: 'Mains',
      price: price,
      imageUrl: null,
      isAvailable: true,
    );

void main() {
  test('adds, increments, and totals cart lines', () {
    final cart = CartController();
    final trattoria = restaurant(1, 'Trattoria');
    final pizza = item(10, 'Pizza', 12.5);

    cart.add(trattoria, pizza);
    cart.add(trattoria, pizza);

    expect(cart.totalItems, 2);
    expect(cart.subtotal, 25);
    expect(cart.restaurantName, 'Trattoria');

    cart.decrement(cart.lines.single);
    expect(cart.totalItems, 1);
    expect(cart.subtotal, 12.5);
  });

  test('switching restaurants starts a new cart', () {
    final cart = CartController();
    cart.add(restaurant(1, 'Trattoria'), item(10, 'Pizza', 12.5));
    cart.add(restaurant(2, 'Smoke'), item(20, 'Ribs', 21));

    expect(cart.restaurantId, 2);
    expect(cart.restaurantName, 'Smoke');
    expect(cart.lines.single.item.name, 'Ribs');
    expect(cart.totalItems, 1);
  });

  test('removing the last line clears the restaurant', () {
    final cart = CartController();
    cart.add(restaurant(1, 'Trattoria'), item(10, 'Pizza', 12.5));
    cart.remove(cart.lines.single);

    expect(cart.isEmpty, true);
    expect(cart.restaurantId, isNull);
    expect(cart.restaurantName, isNull);
    expect(cart.subtotal, 0);
  });
}
