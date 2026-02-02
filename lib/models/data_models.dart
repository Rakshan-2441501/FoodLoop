
enum UserRole { buyer, partner }

class User {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final double latitude;
  final double longitude;
  final List<String> favoriteCategories;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.favoriteCategories = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': id,
      'name': name,
      'email': email,
      'role': role.toString().split('.').last,
      'latitude': latitude,
      'longitude': longitude,
      'favorites': favoriteCategories,
    };
  }

  factory User.fromMap(Map<String, dynamic> map, String id) {
    return User(
      id: id,
      name: map['name'] ?? 'Unknown',
      email: map['email'] ?? '',
      role: map['role'] == 'partner' ? UserRole.partner : UserRole.buyer,
      latitude: (map['latitude'] ?? 0.0).toDouble(),
      longitude: (map['longitude'] ?? 0.0).toDouble(),
      favoriteCategories: List<String>.from(map['favorites'] ?? []),
    );
  }
}

class FoodItem {
  final String id;
  final String partnerId;
  final String partnerName;
  final String title;
  final String description;
  final double originalPrice;
  final double discountedPrice;
  final DateTime availableUntil;
  final String imageUrl;
  final double latitude;
  final double longitude;
  final String category;
  double aiScore;

  FoodItem({
    required this.id,
    required this.partnerId,
    required this.partnerName,
    required this.title,
    required this.description,
    required this.originalPrice,
    required this.discountedPrice,
    required this.availableUntil,
    required this.imageUrl,
    required this.latitude,
    required this.longitude,
    required this.category,
    this.aiScore = 0.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'partnerId': partnerId,
      'partnerName': partnerName,
      'title': title,
      'description': description,
      'originalPrice': originalPrice,
      'discountedPrice': discountedPrice,
      'availableUntil': availableUntil.toIso8601String(),
      'imageUrl': imageUrl,
      'latitude': latitude,
      'longitude': longitude,
      'category': category,
    };
  }

  factory FoodItem.fromMap(Map<String, dynamic> map, String id) {
    return FoodItem(
      id: id,
      partnerId: map['partnerId'] ?? '',
      partnerName: map['partnerName'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      originalPrice: (map['originalPrice'] ?? 0.0).toDouble(),
      discountedPrice: (map['discountedPrice'] ?? 0.0).toDouble(),
      availableUntil: DateTime.tryParse(map['availableUntil'] ?? '') ?? DateTime.now(),
      imageUrl: map['imageUrl'] ?? '',
      latitude: (map['latitude'] ?? 0.0).toDouble(),
      longitude: (map['longitude'] ?? 0.0).toDouble(),
      category: map['category'] ?? '',
    );
  }
  
  double get distance => 0.0;
}

enum OrderStatus {
  pending,
  accepted,
  preparing,
  ready,
  outForDelivery,
  completed,
  cancelled;

  static OrderStatus fromString(String status) {
    return OrderStatus.values.firstWhere((e) => e.name == status, orElse: () => OrderStatus.pending);
  }
}

enum DeliveryType {
  pickup,
  delivery;

  static DeliveryType fromString(String type) {
    return DeliveryType.values.firstWhere((e) => e.name == type, orElse: () => DeliveryType.pickup);
  }
}

class DeliveryAgent {
  final String id;
  final String name;
  final String phone;
  final double latitude;
  final double longitude;

  DeliveryAgent({
    required this.id,
    required this.name,
    required this.phone,
    required this.latitude,
    required this.longitude,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory DeliveryAgent.fromMap(Map<String, dynamic> map) {
    return DeliveryAgent(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      latitude: (map['latitude'] ?? 0.0).toDouble(),
      longitude: (map['longitude'] ?? 0.0).toDouble(),
    );
  }
}

class Order {
  final String id;
  final String userId;
  final String partnerId;
  final List<FoodItem> items;
  final double totalPrice;
  final DeliveryType deliveryType;
  OrderStatus status;
  final DateTime createdAt;
  final String deliveryAddress; 
  DeliveryAgent? deliveryAgent;

  Order({
    required this.id,
    required this.userId,
    required this.partnerId,
    required this.items,
    required this.totalPrice,
    required this.deliveryType,
    this.status = OrderStatus.pending,
    required this.createdAt,
    this.deliveryAddress = '',
    this.deliveryAgent,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'partnerId': partnerId,
      'items': items.map((i) => i.toMap()).toList(),
      'totalPrice': totalPrice,
      'deliveryType': deliveryType.name,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'deliveryAddress': deliveryAddress,
      'deliveryAgent': deliveryAgent?.toMap(),
    };
  }

  factory Order.fromMap(Map<String, dynamic> map, String id) {
    return Order(
      id: id,
      userId: map['userId'] ?? '',
      partnerId: map['partnerId'] ?? '',
      items: (map['items'] as List<dynamic>?)?.map((x) => FoodItem.fromMap(x, '')).toList() ?? [],
      totalPrice: (map['totalPrice'] ?? 0.0).toDouble(),
      deliveryType: DeliveryType.fromString(map['deliveryType']),
      status: OrderStatus.fromString(map['status']),
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
      deliveryAddress: map['deliveryAddress'] ?? '',
      deliveryAgent: map['deliveryAgent'] != null ? DeliveryAgent.fromMap(map['deliveryAgent']) : null,
    );
  }
}
