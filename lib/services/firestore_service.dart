import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:food_loop/models/data_models.dart';


class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- Users ---
  Future<User?> getUser(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return User.fromMap(doc.data() as Map<String, dynamic>, uid);
      }
    } catch (e) {
      print("Error fetching user: $e");
    }
    return null;
  }

  // --- Food Items ---
  Stream<List<FoodItem>> getAvailableItems() {
    return _db.collection('items')
      .where('availableUntil', isGreaterThan: DateTime.now().toIso8601String())
      .snapshots()
      .map((snapshot) {
        return snapshot.docs.map((doc) => FoodItem.fromMap(doc.data(), doc.id)).toList();
      });
  }

  Future<void> addFoodItem(FoodItem item) async {
    try {
      await _db.collection('items').add(item.toMap());
    } catch (e) {
      print("Error adding item: $e");
      rethrow;
    }
  }

  // --- Orders ---
  Future<void> createOrder(Order order) async {
    try {
      await _db.collection('orders').doc(order.id).set(order.toMap());
    } catch (e) {
      print("Error creating order: $e");
      rethrow;
    }
  }

  Stream<List<Order>> getOrders(String userId, UserRole role) {
    Query query = _db.collection('orders');

    if (role == UserRole.buyer) {
      query = query.where('userId', isEqualTo: userId);
    } else {
      query = query.where('partnerId', isEqualTo: userId);
    }

    return query.snapshots().map((snapshot) {
      List<Order> orders = snapshot.docs.map((doc) => Order.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList();
      orders.sort((a,b) => b.createdAt.compareTo(a.createdAt)); 
      return orders;
    });
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    try {
      await _db.collection('orders').doc(orderId).update({'status': status.name});
    } catch (e) {
      print("Error updating status: $e");
      rethrow;
    }
  }

  Future<void> updateOrderDeliveryAgent(String orderId, DeliveryAgent agent) async {
    try {
      await _db.collection('orders').doc(orderId).update({
        'deliveryAgent': agent.toMap()
      });
    } catch (e) {
      print("Error updating agent: $e");
      rethrow;
    }
  }
}
