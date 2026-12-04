import 'dart:convert';
import 'dart:developer' as developer;

import 'package:http/http.dart' as http;

import '../core/app_config.dart';
import '../models/order.dart';
import '../models/restaurant.dart';

class ApiException implements Exception {
  const ApiException(this.message, [this.statusCode]);

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({String? baseUrl, http.Client? httpClient})
      : _baseUrl = (baseUrl ?? AppConfig.normalizedApiBaseUrl)
            .replaceAll(RegExp(r'/+$'), ''),
        _http = httpClient ?? http.Client();

  final String _baseUrl;
  final http.Client _http;

  Uri _uri(String path, [Map<String, String>? query]) {
    final uri = Uri.parse('$_baseUrl/$path');
    return query == null || query.isEmpty
        ? uri
        : uri.replace(queryParameters: query);
  }

  Future<List<Restaurant>> getRestaurants() async {
    final response = await _get('restaurants');
    final body = jsonDecode(response.body) as List<dynamic>;
    return body
        .map((item) => Restaurant.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<RestaurantDetail?> getRestaurant(int id) async {
    final response = await _http
        .get(_uri('restaurants/$id'))
        .timeout(const Duration(seconds: 20));
    if (response.statusCode == 404) {
      return null;
    }
    _ensureSuccess(response);
    return RestaurantDetail.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<List<Order>> getOrders({int? restaurantId, String? status}) async {
    final query = <String, String>{};
    if (restaurantId != null) {
      query['restaurantId'] = restaurantId.toString();
    }
    if (status != null && status.isNotEmpty) {
      query['status'] = status;
    }
    final response = await _http
        .get(_uri('orders', query))
        .timeout(const Duration(seconds: 20));
    _ensureSuccess(response);
    final body = jsonDecode(response.body) as List<dynamic>;
    return body
        .map((item) => Order.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<Order?> getOrder(int id) async {
    final response = await _http
        .get(_uri('orders/$id'))
        .timeout(const Duration(seconds: 20));
    if (response.statusCode == 404) {
      return null;
    }
    _ensureSuccess(response);
    return Order.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<Order> createOrder(CreateOrderRequest request) async {
    final response = await _http
        .post(
          _uri('orders'),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode(request.toJson()),
        )
        .timeout(const Duration(seconds: 25));
    _ensureSuccess(response);
    return Order.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<http.Response> _get(String path) async {
    final response = await _http
        .get(_uri(path))
        .timeout(const Duration(seconds: 20));
    _ensureSuccess(response);
    return response;
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }

    var message = 'The request failed (${response.statusCode}).';
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final direct = decoded['message'];
        if (direct is String && direct.isNotEmpty) {
          message = direct;
        } else {
          final errors = decoded['errors'];
          if (errors is Map<String, dynamic>) {
            final messages = errors.values
                .expand((value) => value is List ? value : [value])
                .whereType<String>()
                .where((value) => value.isNotEmpty);
            if (messages.isNotEmpty) {
              message = messages.join(' ');
            }
          }
        }
      }
    } on FormatException {
      // Keep the generic message.
    }

    developer.log('API error ${response.statusCode}: $message');
    throw ApiException(message, response.statusCode);
  }
}
