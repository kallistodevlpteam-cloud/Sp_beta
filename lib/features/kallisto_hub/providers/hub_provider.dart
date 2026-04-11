import 'package:flutter/material.dart';

class Order {
  final String id;
  final String projectName;
  final String orderDate;
  final String expectedDate;
  final String totalAmount;
  final int itemCount;
  final String status; // 'Processing', 'Delivered'
  final bool isManualBooking;

  Order({
    required this.id,
    required this.projectName,
    required this.orderDate,
    required this.expectedDate,
    required this.totalAmount,
    required this.itemCount,
    this.status = 'Processing',
    this.isManualBooking = true,
  });
}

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

class HubProvider with ChangeNotifier {
  final List<Order> _orders = [
    // Initial mock data as per screen
    Order(
      id: 'ORD-1775622431652',
      projectName: 'Skyline Apartment',
      orderDate: '13/07/2026',
      expectedDate: '13/07/2026',
      totalAmount: '₹17,50,000',
      itemCount: 12,
      status: 'Processing',
    ),
    Order(
      id: 'ORD-1775622431652',
      projectName: 'Skyline Apartment',
      orderDate: '13/07/2026',
      expectedDate: '13/07/2026',
      totalAmount: '₹17,50,000',
      itemCount: 12,
      status: 'Delivered',
    ),
  ];

  final List<Product> _savedProducts = [];
  final List<CartItem> _cartItems = [];

  List<Order> get orders => _orders;
  List<Order> get activeOrders => _orders.where((o) => o.status == 'Processing').toList();
  List<Order> get completedOrders => _orders.where((o) => o.status == 'Delivered').toList();
  
  List<Product> get savedProducts => _savedProducts;
  List<CartItem> get cartItems => _cartItems;
  int get cartCount => _cartItems.length;

  double get totalCartValue {
    return _cartItems
        .where((item) => item.isSelected)
        .fold(0.0, (sum, item) => sum + (item.product.priceValue * item.quantity));
  }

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

  void addOrder(Order order) {
    _orders.insert(0, order);
    notifyListeners();
  }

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
