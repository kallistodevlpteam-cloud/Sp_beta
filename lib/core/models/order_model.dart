/// Represents a Kallisto Hub marketplace order.
/// Named 'HubOrder' to avoid conflict with cloud_firestore's 'Order' enum
/// (used internally for query ordering direction).
class HubOrder {
  final String id;
  final String projectName;
  final String orderDate;
  final String expectedDate;
  final String totalAmount;
  final int itemCount;
  final String status; // 'Processing', 'Delivered'
  final bool isManualBooking;

  HubOrder({
    required this.id,
    required this.projectName,
    required this.orderDate,
    required this.expectedDate,
    required this.totalAmount,
    required this.itemCount,
    this.status = 'Processing',
    this.isManualBooking = true,
  });

  HubOrder copyWith({String? status}) => HubOrder(
        id: id,
        projectName: projectName,
        orderDate: orderDate,
        expectedDate: expectedDate,
        totalAmount: totalAmount,
        itemCount: itemCount,
        status: status ?? this.status,
        isManualBooking: isManualBooking,
      );

  factory HubOrder.fromJson(Map<String, dynamic> json) => HubOrder(
        id: json['id'] ?? '',
        projectName: json['projectName'] ?? '',
        orderDate: json['orderDate'] ?? '',
        expectedDate: json['expectedDate'] ?? '',
        totalAmount: json['totalAmount'] ?? '',
        itemCount: json['itemCount'] ?? 0,
        status: json['status'] ?? 'Processing',
        isManualBooking: json['isManualBooking'] ?? true,
      );

  Map<String, dynamic> toJson() => {
        'projectName': projectName,
        'orderDate': orderDate,
        'expectedDate': expectedDate,
        'totalAmount': totalAmount,
        'itemCount': itemCount,
        'status': status,
        'isManualBooking': isManualBooking,
      };
}
