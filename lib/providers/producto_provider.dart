import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../services/api_service.dart';

class ProductoProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Producto> _productos = [];
  bool _isLoading = false;

  List<Producto> get productos => _productos;
  bool get isLoading => _isLoading;

  Future<void> fetchProductos() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.get('/products?limit=20');
      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        _productos = data.map((item) => Producto.fromJson(item)).toList();
      }
    } catch (e) {
      debugPrint('Error fetchProductos: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createProducto(Producto producto) async {
    try {
      final response = await _apiService.post('/products', producto.toJson());
      if (response.statusCode == 201 || response.statusCode == 200) {
        await fetchProductos();
        return true;
      }
    } catch (e) {
      debugPrint('Error createProducto: $e');
    }
    return false;
  }

  Future<bool> updateProducto(Producto producto) async {
    try {
      final response = await _apiService.put('/products/${producto.id}', producto.toJson());
      if (response.statusCode == 200) {
        await fetchProductos();
        return true;
      }
    } catch (e) {
      debugPrint('Error updateProducto: $e');
    }
    return false;
  }

  Future<bool> deleteProducto(int id) async {
    try {
      final response = await _apiService.delete('/products/$id');
      if (response.statusCode == 200 || response.statusCode == 204) {
        _productos.removeWhere((p) => p.id == id);
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint('Error deleteProducto: $e');
    }
    return false;
  }
}