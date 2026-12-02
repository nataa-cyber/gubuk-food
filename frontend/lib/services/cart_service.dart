
import 'package:flutter/foundation.dart';
import '../models/menu_model.dart';
import '../models/cart_item_model.dart';

class CartService extends ChangeNotifier {
  static final CartService _instance = CartService._internal();

  factory CartService() => _instance;

  CartService._internal();

  final List<CartItemModel> _items = [];

  List<CartItemModel> get items => List.unmodifiable(_items);

  // Jarak pelanggan dari toko dalam kilometer.
  double? _deliveryDistanceKm;

  double? get deliveryDistanceKm => _deliveryDistanceKm;

  bool get hasDeliveryLocation => _deliveryDistanceKm != null;

  // Mengatur jarak setelah pelanggan memilih lokasi.
  void setDeliveryDistance(double distanceKm) {
    if (distanceKm < 0) return;

    _deliveryDistanceKm = distanceKm;
    notifyListeners();
  }

  int get totalItemCount {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  double get subtotal {
    return _items.fold(0.0, (sum, item) => sum + item.subtotal);
  }

  // Gratis sampai 5 km.
  // Di atas 5 km: Rp3.000 dikali jarak yang dibulatkan ke atas.
  double get deliveryFee {
    if (_deliveryDistanceKm == null || _deliveryDistanceKm! <= 5) {
      return 0;
    }

    return (_deliveryDistanceKm!.ceil() * 3000).toDouble();
  }

  double get serviceFee => 2000.0;

  double get totalAmount => subtotal + deliveryFee + serviceFee;

  void addItem(MenuModel menu) {
    final index = _items.indexWhere(
      (element) => element.menu.id == menu.id,
    );

    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(CartItemModel(menu: menu, quantity: 1));
    }

    notifyListeners();
  }

  void incrementItem(int menuId) {
    final index = _items.indexWhere(
      (element) => element.menu.id == menuId,
    );

    if (index >= 0) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  void decrementItem(int menuId) {
    final index = _items.indexWhere(
      (element) => element.menu.id == menuId,
    );

    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }

      notifyListeners();
    }
  }

  void removeItem(int menuId) {
    _items.removeWhere((element) => element.menu.id == menuId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _deliveryDistanceKm = null;
    notifyListeners();
  }
}
