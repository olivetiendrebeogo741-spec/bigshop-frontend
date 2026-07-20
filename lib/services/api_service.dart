import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/product.dart';
import '../models/order.dart';
import '../models/order_stats.dart';
import '../models/cart_item.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  Map<String, String> _authHeaders(String? token) {
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  String _extractErrorMessage(http.Response response) {
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return body['message'] as String? ?? 'Erreur inconnue';
    } catch (_) {
      return 'Erreur ${response.statusCode}';
    }
  }

  Future<List<Product>> fetchProducts() async {
    final response = await http.get(Uri.parse(ApiConfig.products));
    if (response.statusCode != 200) {
      throw ApiException(_extractErrorMessage(response));
    }
    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data.map((json) => Product.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<List<Product>> fetchAllProductsAdmin(String token) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.products}/admin/all'),
      headers: _authHeaders(token),
    );
    if (response.statusCode != 200) {
      throw ApiException(_extractErrorMessage(response));
    }
    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data.map((json) => Product.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<Map<String, dynamic>> createOrder({
    required String customerName,
    required String phone,
    required String deliveryAddress,
    required List<CartItem> items,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConfig.orders),
      headers: _authHeaders(null),
      body: jsonEncode({
        'customerName': customerName,
        'phone': phone,
        'deliveryAddress': deliveryAddress,
        'items': items
            .map((item) => {
                  'productId': item.product.id,
                  'quantity': item.quantity,
                })
            .toList(),
      }),
    );

    if (response.statusCode != 201) {
      throw ApiException(_extractErrorMessage(response));
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Order> fetchOrderById(String orderId) async {
    final response = await http.get(Uri.parse('${ApiConfig.orders}/$orderId'));
    if (response.statusCode != 200) {
      throw ApiException(_extractErrorMessage(response));
    }
    return Order.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await http.post(
      Uri.parse(ApiConfig.login),
      headers: _authHeaders(null),
      body: jsonEncode({'username': username, 'password': password}),
    );

    if (response.statusCode != 200) {
      throw ApiException(_extractErrorMessage(response));
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<Order>> fetchOrders(String token) async {
    final response = await http.get(
      Uri.parse(ApiConfig.orders),
      headers: _authHeaders(token),
    );
    if (response.statusCode != 200) {
      throw ApiException(_extractErrorMessage(response));
    }
    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data.map((json) => Order.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<OrderStats> fetchOrderStats(String token) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.orders}/stats'),
      headers: _authHeaders(token),
    );
    if (response.statusCode != 200) {
      throw ApiException(_extractErrorMessage(response));
    }
    return OrderStats.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> updateOrderStatus(String token, String orderId, String status) async {
    final response = await http.patch(
      Uri.parse('${ApiConfig.orders}/$orderId/status'),
      headers: _authHeaders(token),
      body: jsonEncode({'status': status}),
    );
    if (response.statusCode != 200) {
      throw ApiException(_extractErrorMessage(response));
    }
  }

  Future<void> deleteOrder(String token, String orderId) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.orders}/$orderId'),
      headers: _authHeaders(token),
    );
    if (response.statusCode != 200) {
      throw ApiException(_extractErrorMessage(response));
    }
  }

  Future<void> createProduct({
    required String token,
    required String name,
    required String description,
    required double price,
    required String category,
    required int rating,
    required List<int> imageBytes,
    required String imageFilename,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse(ApiConfig.products))
      ..headers['Authorization'] = 'Bearer $token'
      ..fields['name'] = name
      ..fields['description'] = description
      ..fields['price'] = price.toString()
      ..fields['category'] = category
      ..fields['rating'] = rating.toString()
      ..files.add(http.MultipartFile.fromBytes('image', imageBytes, filename: imageFilename));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 201) {
      throw ApiException(_extractErrorMessage(response));
    }
  }

  Future<void> updateProduct({
    required String token,
    required String productId,
    String? name,
    String? description,
    double? price,
    String? category,
    int? rating,
    bool? isAvailable,
    List<int>? imageBytes,
    String? imageFilename,
  }) async {
    final request = http.MultipartRequest(
      'PUT',
      Uri.parse('${ApiConfig.products}/$productId'),
    )..headers['Authorization'] = 'Bearer $token';

    if (name != null) request.fields['name'] = name;
    if (description != null) request.fields['description'] = description;
    if (price != null) request.fields['price'] = price.toString();
    if (category != null) request.fields['category'] = category;
    if (rating != null) request.fields['rating'] = rating.toString();
    if (isAvailable != null) request.fields['isAvailable'] = isAvailable.toString();
    if (imageBytes != null && imageFilename != null) {
      request.files.add(http.MultipartFile.fromBytes('image', imageBytes, filename: imageFilename));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 200) {
      throw ApiException(_extractErrorMessage(response));
    }
  }

  Future<void> deleteProduct(String token, String productId) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.products}/$productId'),
      headers: _authHeaders(token),
    );
    if (response.statusCode != 200) {
      throw ApiException(_extractErrorMessage(response));
    }
  }
}
