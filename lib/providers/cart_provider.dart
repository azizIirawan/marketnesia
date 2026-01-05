import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/cart_item.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);

  void add(Product product, int quantity) {
    final index = _items.indexWhere((i) => i.product.id == product.id);
    if (index >= 0) {
      _items[index].quantity += quantity;
    } else {
      _items.add(CartItem(
        product: product,
        quantity: quantity,
        isSelected: false, // ✅ pastikan default false
      ));
    }
    notifyListeners();
  }

  void remove(CartItem item) {
    _items.remove(item);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  // ✅ toggle pilihan produk
  void toggleSelection(CartItem item, bool selected) {
    final index = _items.indexOf(item);
    if (index >= 0) {
      _items[index].isSelected = selected;
      notifyListeners();
    }
  }

  // ✅ ambil hanya produk yang dipilih
  List<CartItem> get selectedItems =>
      _items.where((i) => i.isSelected).toList();
}

