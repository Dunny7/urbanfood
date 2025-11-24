import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/api_service.dart';

class Product {
  final int id;
  final String name;
  final int price;
  int quantity;
  Product({required this.id, required this.name, required this.price, required this.quantity});
}

class ProductProvider with ChangeNotifier {
  List<Product> products = [];
  final ApiService api = ApiService();
  String? token;

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString('token');
  }

  Future<bool> fetchProducts() async {
    await loadToken();
    if (token == null) return false;
    final res = await api.getProducts(token!);
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List;
      products = list.map((e) => Product(id:e['id'], name:e['name'], price:e['price'], quantity:e['quantity'])).toList();
      notifyListeners();
      return true;
    }
    return false;
  }

  void addToCart(int productId, int qty) {
    final p = products.firstWhere((e) => e.id==productId);
    p.quantity -= qty; // local optimistic update
    notifyListeners();
  }
}
