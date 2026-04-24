import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/firebase/firestore_service.dart';
import '../../../core/models/order_model.dart';



class Product {
  final String id;
  final String title;
  final String subtitle;
  final String price; // e.g. "₹385"
  final String delivery;
  final String unit;
  final String image;

  Product({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.delivery,
    required this.unit,
    required this.image,
  });

  Map<String, String> toMap() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'price': price,
      'delivery': delivery,
      'unit': unit,
      'image': image,
    };
  }

  double get priceValue {
    final cleaned = price.replaceAll('₹', '').replaceAll(',', '');
    return double.tryParse(cleaned) ?? 0.0;
  }
}

class CartItem {
  final Product product;
  int quantity;
  bool isSelected;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.isSelected = true,
  });
}

// ─── Provider ─────────────────────────────────────────────────────────────────

class HubProvider with ChangeNotifier {
  // Orders — streamed from Firestore
  List<HubOrder> _orders = [];
  StreamSubscription<List<HubOrder>>? _ordersSubscription;
  bool _ordersLoading = false;

  // Cart — session only (intentional UX: clear on restart)
  final List<Product> _savedProducts = [];
  final List<CartItem> _cartItems = [];

  // ─── Getters ───────────────────────────────────────────────────────
  List<HubOrder> get orders => _orders;
  List<HubOrder> get activeOrders => _orders.where((o) => o.status == 'Processing').toList();
  List<HubOrder> get completedOrders => _orders.where((o) => o.status == 'Delivered').toList();
  bool get ordersLoading => _ordersLoading;

  List<Product> get savedProducts => _savedProducts;
  List<CartItem> get cartItems => _cartItems;
  int get cartCount => _cartItems.length;

  double get totalCartValue {
    return _cartItems
        .where((item) => item.isSelected)
        .fold(0.0, (sum, item) => sum + (item.product.priceValue * item.quantity));
  }

  // ─── Orders — Firestore stream ─────────────────────────────────────

  /// Start listening to this user's orders in Firestore.
  void startListening() {
    _ordersLoading = true;
    notifyListeners();
    _ordersSubscription?.cancel();
    _ordersSubscription = FirestoreService.ordersStream().listen(
      (list) {
        _orders = list;
        _ordersLoading = false;
        notifyListeners();
      },
      onError: (_) {
        _ordersLoading = false;
        notifyListeners();
      },
    );
  }

  void stopListening() {
    _ordersSubscription?.cancel();
    _ordersSubscription = null;
  }

  @override
  void dispose() {
    stopListening();
    super.dispose();
  }

  /// Add a new order — writes to Firestore, stream auto-refreshes list.
  Future<void> addOrder(HubOrder order) async {
    try {
      await FirestoreService.addOrder(order);
      // Stream listener updates _orders automatically.
    } catch (_) {
      // Optimistic local insert as fallback (e.g., offline)
      _orders.insert(0, order);
      notifyListeners();
    }
  }

  /// Update order status in Firestore.
  Future<void> updateOrderStatus(String id, String status) async {
    await FirestoreService.updateOrderStatus(id, status);
  }

  // ─── Cart — session only ───────────────────────────────────────────

  void addToCart(Product product, int quantity) {
    final index = _cartItems.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      _cartItems[index].quantity += quantity;
    } else {
      _cartItems.add(CartItem(product: product, quantity: quantity));
    }
    notifyListeners();
  }

  void removeFromCart(String productId) {
    _cartItems.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void updateCartQuantity(String productId, int delta) {
    final index = _cartItems.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      final newQty = _cartItems[index].quantity + delta;
      if (newQty > 0) {
        _cartItems[index].quantity = newQty;
        notifyListeners();
      }
    }
  }

  void toggleCartItemSelection(String productId) {
    final index = _cartItems.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      _cartItems[index].isSelected = !_cartItems[index].isSelected;
      notifyListeners();
    }
  }

  // ─── Saved products — session only ────────────────────────────────

  void toggleSaveProduct(Product product) {
    final index = _savedProducts.indexWhere((p) => p.id == product.id);
    if (index >= 0) {
      _savedProducts.removeAt(index);
    } else {
      _savedProducts.add(product);
    }
    notifyListeners();
  }

  bool isProductSaved(String productId) {
    return _savedProducts.any((p) => p.id == productId);
  }
}
