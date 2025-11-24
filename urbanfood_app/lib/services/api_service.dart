import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';

class ApiService {
  final String base = BASE_URL;

  Future<Map<String,dynamic>> login(String email, String password) async {
    final url = Uri.parse('\$base/auth/login');
    final res = await http.post(url, body: jsonEncode({'email': email, 'password': password}), headers: {'Content-Type':'application/json'});
    return {'status': res.statusCode, 'body': res.body};
  }

  Future<http.Response> getProducts(String token) async {
    final url = Uri.parse('\$base/products');
    final res = await http.get(url, headers: {'Authorization':'Bearer \$token'});
    return res;
  }

  Future<http.Response> postSale(String token, Map body) async {
    final url = Uri.parse('\$base/sales');
    final res = await http.post(url, body: jsonEncode(body), headers: {'Authorization':'Bearer \$token','Content-Type':'application/json'});
    return res;
  }

  Future<http.Response> updateInventory(String token, int productId, Map body) async {
    final url = Uri.parse('\$base/inventory/\$productId');
    final res = await http.put(url, body: jsonEncode(body), headers: {'Authorization':'Bearer \$token','Content-Type':'application/json'});
    return res;
  }
}
