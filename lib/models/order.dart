class OrderItem {
  final String productId;
  final int quantity;
  final double price;
  final String name;
  final String? imageUrl;

  const OrderItem({
    required this.productId,
    required this.quantity,
    required this.price,
    this.name = '',
    this.imageUrl,
  });

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
        productId: j['product_id'].toString(),
        quantity: (j['quantity'] as num?)?.toInt() ?? 1,
        price: (j['price'] as num?)?.toDouble() ?? 0,
        name: j['name']?.toString() ?? '',
        imageUrl: j['image_url']?.toString(),
      );

  double get lineTotal => price * quantity;
}

class TimelineStep {
  final String status;
  final String label;
  final bool completed;
  final bool current;
  final String? timestamp;
  final String? note;

  const TimelineStep({
    required this.status,
    required this.label,
    required this.completed,
    required this.current,
    this.timestamp,
    this.note,
  });

  factory TimelineStep.fromJson(Map<String, dynamic> j) => TimelineStep(
        status: j['status']?.toString() ?? '',
        label: j['label']?.toString() ?? '',
        completed: j['completed'] == true,
        current: j['current'] == true,
        timestamp: j['timestamp']?.toString(),
        note: j['note']?.toString(),
      );
}

class Order {
  final String id;
  final String customerName;
  final String phone;
  final String? email;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final double totalAmount;
  final String status;
  final String paymentMethod;
  final int giftPacking;
  final String? createdAt;
  final List<OrderItem> items;
  final List<TimelineStep> timeline;

  const Order({
    required this.id,
    required this.customerName,
    required this.phone,
    this.email,
    required this.address,
    required this.city,
    required this.state,
    required this.pincode,
    required this.totalAmount,
    this.status = 'placed',
    this.paymentMethod = 'cod',
    this.giftPacking = 0,
    this.createdAt,
    this.items = const [],
    this.timeline = const [],
  });

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        id: j['id']?.toString() ?? '',
        customerName: j['customer_name']?.toString() ?? '',
        phone: j['phone']?.toString() ?? '',
        email: j['email']?.toString(),
        address: j['address']?.toString() ?? '',
        city: j['city']?.toString() ?? '',
        state: j['state']?.toString() ?? '',
        pincode: j['pincode']?.toString() ?? '',
        totalAmount: (j['total_amount'] as num?)?.toDouble() ?? 0,
        status: j['status']?.toString() ?? 'placed',
        paymentMethod: j['payment_method']?.toString() ?? 'cod',
        giftPacking: (j['gift_packing'] as num?)?.toInt() ?? 0,
        createdAt: j['created_at']?.toString(),
        items: (j['items'] as List? ?? []).map((e) => OrderItem.fromJson(e as Map<String, dynamic>)).toList(),
        timeline: (j['timeline'] as List? ?? []).map((e) => TimelineStep.fromJson(e as Map<String, dynamic>)).toList(),
      );

  String get paymentLabel => switch (paymentMethod) {
        'upi' => 'UPI / Google Pay',
        'card' => 'Card',
        _ => 'Cash on Delivery',
      };
}
