import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';
import 'dart:convert';

class AuthService with ChangeNotifier {
  String? token;
  String role = 'vendor';
  final ApiService api = ApiService();

  Future<bool> login(String email, String password) async {
    final res = await api.login(email, password);
    if (res['status'] == 200) {
      final body = jsonDecode(res['body']);
      token = body['access_token'];
      // Guardar token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token!);
      // nota: backend no retorna role en token body aquí, se asumirá vendor.
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    notifyListeners();
  }

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString('token');
    notifyListeners();
  }
}
