import 'dart:math';
import '../models/data_models.dart';

class AIService {
  // Simplified Haversine formula for mock distance (in km)
  static double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    var p = 0.017453292519943295;
    var c = cos;
    var a = 0.5 - c((lat2 - lat1) * p) / 2 + 
        c(lat1 * p) * c(lat2 * p) * 
        (1 - c((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a));
  }

  static List<FoodItem> personalizeRecommendations(User user, List<FoodItem> items) {
    // 1. Calculate scores
    for (var item in items) {
      double score = 0.0;

      // Distance Factor (Lower is better)
      double dist = calculateDistance(user.latitude, user.longitude, item.latitude, item.longitude);
      if (dist < 1.0) {
        score += 50;
      } else if (dist < 5.0) {
        score += 30;
      } else if (dist < 10.0) {
        score += 10;
      }
      
      // Price/Discount Factor
      double discountPercent = (item.originalPrice - item.discountedPrice) / item.originalPrice;
      score += discountPercent * 40; // Up to 40 points for 100% off

      // User Preference Factor
      if (user.favoriteCategories.contains(item.category)) {
        score += 20;
      }

      // Time Factor (Urgency)
      Duration remaining = item.availableUntil.difference(DateTime.now());
      if (remaining.inHours < 2) {
        score += 15;
      }

      item.aiScore = score;
    }

    // 2. Sort by Score
    items.sort((a, b) => b.aiScore.compareTo(a.aiScore));
    return items;
  }
}

class MockData {
  static User currentUser = User(
    id: 'u1',
    name: 'Rakshan',
    email: 'test@email.com',
    role: UserRole.buyer, // Default for demo
    latitude: 12.9716, // Bangalore coordinates for demo
    longitude: 77.5946,
    favoriteCategories: ['Bakery', 'Indian'],
  );

  static List<FoodItem> foodItems = [
    FoodItem(
      id: 'f1',
      partnerId: 'p1',
      partnerName: 'Fresh Bakes',
      title: 'Assorted Pastries Box',
      description: 'A mix of croissants and danishes baked this morning.',
      originalPrice: 500,
      discountedPrice: 200,
      availableUntil: DateTime.now().add(const Duration(hours: 3)),
      imageUrl: 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?auto=format&fit=crop&w=800&q=80',
      latitude: 12.9720,
      longitude: 77.5950,
      category: 'Bakery',
    ),
    FoodItem(
      id: 'f2',
      partnerId: 'p2',
      partnerName: 'Curry House',
      title: 'Vegetable Biryani',
      description: 'Family pack size, prepared for lunch service.',
      originalPrice: 350,
      discountedPrice: 150,
      availableUntil: DateTime.now().add(const Duration(hours: 4)),
      imageUrl: 'https://images.unsplash.com/photo-1589302168068-964664d93dc0?auto=format&fit=crop&w=800&q=80',
      latitude: 12.9800,
      longitude: 77.6000,
      category: 'Indian',
    ),
    FoodItem(
      id: 'f3',
      partnerId: 'p3',
      partnerName: 'Green Salad Bar',
      title: 'Quinoa Power Salad',
      description: 'Healthy organic salad with avocado and dressing.',
      originalPrice: 280,
      discountedPrice: 140,
      availableUntil: DateTime.now().add(const Duration(hours: 1)),
      imageUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=800&q=80',
      latitude: 12.9600,
      longitude: 77.5800,
      category: 'Healthy',
    ),
    FoodItem(
      id: 'f4',
      partnerId: 'p4',
      partnerName: 'Pizza Point',
      title: 'Pepperoni Pizza (Last 2 slices)',
      description: 'Gourmet pepperoni pizza slices.',
      originalPrice: 200,
      discountedPrice: 80,
      availableUntil: DateTime.now().add(const Duration(minutes: 45)),
      imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=800&q=80',
      latitude: 12.9750,
      longitude: 77.5900,
      category: 'Fast Food',
    ),
  ];
}
