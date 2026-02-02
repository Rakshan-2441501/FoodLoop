import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import '../models/data_models.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/mock_service.dart'; 

class AppProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  User? _currentUser;
  List<FoodItem> _availableItems = [];
  List<Order> _activeOrders = [];
  bool _isLoading = false;

  StreamSubscription? _itemsSubscription;
  StreamSubscription? _ordersSubscription;
  StreamSubscription? _authSubscription;

  User? get currentUser => _currentUser;
  List<FoodItem> get availableItems => _availableItems;
  List<Order> get activeOrders => _activeOrders;
  bool get isLoading => _isLoading;

  AppProvider() {
    _init();
  }

  void _init() {
    _authSubscription = _authService.authStateChanges.listen((auth.User? firebaseUser) async {
      if (firebaseUser != null) {
        _isLoading = true;
        notifyListeners();
        
        await _loadUserData(firebaseUser.uid);
        
        _isLoading = false;
        notifyListeners();
      } else {
        _currentUser = null;
        _availableItems = [];
        _activeOrders = [];
        _itemsSubscription?.cancel();
        _ordersSubscription?.cancel();
        notifyListeners();
      }
    });
  }

  Future<void> _loadUserData(String uid) async {
    _currentUser = await _firestoreService.getUser(uid);
    if (_currentUser == null) {
      return; 
    }
    _setupStreams();
  }

  void _setupStreams() {
    _itemsSubscription?.cancel();
    _ordersSubscription?.cancel();

    if (_currentUser == null) return;

    _itemsSubscription = _firestoreService.getAvailableItems().listen((items) {
      if (_currentUser!.role == UserRole.buyer) {
         var personalized = AIService.personalizeRecommendations(_currentUser!, items);
         _availableItems = personalized;
      } else {
         _availableItems = items;
      }
      notifyListeners();
    });

    _ordersSubscription = _firestoreService.getOrders(_currentUser!.id, _currentUser!.role).listen((orders) {
      _activeOrders = orders;
      notifyListeners();
    });
  }

  Future<void> logout() async {
    await _authService.signOut();
  }

  Future<void> addFoodItem(FoodItem item) async {
    await _firestoreService.addFoodItem(item);
  }

  Future<String> createOrder(List<FoodItem> items, double total, DeliveryType type, String address) async {
    if (_currentUser == null) throw "User not logged in";

    final orderId = 'o${DateTime.now().millisecondsSinceEpoch}';

    final order = Order(
      id: orderId,
      userId: _currentUser!.id,
      partnerId: items.first.partnerId,
      items: items,
      totalPrice: total,
      deliveryType: type,
      createdAt: DateTime.now(),
      deliveryAddress: address,
      status: OrderStatus.pending,
    );

    await _firestoreService.createOrder(order);
    return orderId;
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await _firestoreService.updateOrderStatus(orderId, status);
  }

  Future<void> updateDeliveryLocation(String orderId, double lat, double lng) async {
    try {
      final orderIndex = _activeOrders.indexWhere((o) => o.id == orderId);
      if (orderIndex != -1) {
        final order = _activeOrders[orderIndex];
        if (order.deliveryAgent != null) {
           final updatedAgent = DeliveryAgent(
             id: order.deliveryAgent!.id,
             name: order.deliveryAgent!.name,
             phone: order.deliveryAgent!.phone,
             latitude: lat,
             longitude: lng,
           );
           await _firestoreService.updateOrderDeliveryAgent(orderId, updatedAgent);
        }
      }
    } catch (e) {
      print("Error updating location: $e");
    }
  }

  @override
  void dispose() {
    _itemsSubscription?.cancel();
    _ordersSubscription?.cancel();
    _authSubscription?.cancel();
    super.dispose();
  }
}
