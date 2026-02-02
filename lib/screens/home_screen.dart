import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:food_loop/core/theme.dart';
import 'package:food_loop/models/data_models.dart';
import 'package:food_loop/providers/app_provider.dart';
import 'package:food_loop/widgets/custom_widgets.dart';
import 'package:food_loop/screens/user/checkout_screen.dart';

class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    // Safe to access currentUser! because MainWrapper handles null check
    final isBuyer = provider.currentUser!.role == UserRole.buyer;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HomeHeader(user: provider.currentUser!),
          Expanded(
            child: isBuyer
                ? _BuyerFeed(items: provider.availableItems)
                : const _PartnerDashboard(),
          ),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  final User user;
  const _HomeHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Good Morning,",
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                user.name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          Container(
             padding: const EdgeInsets.all(10),
             decoration: BoxDecoration(
               color: AppTheme.primary.withOpacity(0.1),
               shape: BoxShape.circle,
             ),
             child: const Icon(Icons.notifications_none, color: AppTheme.primary),
          ),
        ],
      ),
    );
  }
}

class _BuyerFeed extends StatelessWidget {
  final List<FoodItem> items;
  const _BuyerFeed({required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Text("No items available nearby", style: TextStyle(color: AppTheme.textSecondary)),
      );
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      children: [
        // Search
        TextField(
          decoration: const InputDecoration(
            hintText: "Search for cravings...",
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 24),
        
        const SectionHeader(title: "Recommended for You"),
        SizedBox(
          height: 260,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: items.take(3).length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: SizedBox(
                   width: 280,
                   child: _FeaturedFoodCard(item: items[index]),
                ),
              );
            },
          ),
        ).animate().fadeIn().slideX(),

        const SizedBox(height: 24),
        const SectionHeader(title: "Nearby Surplus"),
        ...items.skip(3).map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _CompactFoodCard(item: item),
        )),
      ],
    );
  }
}

class _FeaturedFoodCard extends StatelessWidget {
  final FoodItem item;
  const _FeaturedFoodCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      padding: EdgeInsets.zero,
      onTap: () {
        // Details
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                image: DecorationImage(
                  image: NetworkImage(item.imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star, size: 14, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            "${(item.aiScore / 20).clamp(1.0, 5.0).toStringAsFixed(1)}",
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1)),
                    Text(
                      "₹ ${item.discountedPrice.toInt()}",
                      style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Text(item.partnerName, style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      "₹${item.originalPrice.toInt()}",
                      style: const TextStyle(
                        decoration: TextDecoration.lineThrough,
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        "${((1 - item.discountedPrice/item.originalPrice)*100).toInt()}% OFF",
                        style: const TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.access_time, size: 14, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                       "${item.availableUntil.difference(DateTime.now()).inHours}h left",
                       style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 36,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => CheckoutScreen(item: item)));
                    },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text("Rescue Meal"),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _CompactFoodCard extends StatelessWidget {
  final FoodItem item;
  const _CompactFoodCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      padding: EdgeInsets.zero,
      child: Row(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
              image: DecorationImage(
                image: NetworkImage(item.imageUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                   Text(item.partnerName, style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                   const SizedBox(height: 8),
                   Row(
                     children: [
                       Text("₹${item.discountedPrice.toInt()}", style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary)),
                       const SizedBox(width: 8),
                       Text("₹${item.originalPrice.toInt()}", style: const TextStyle(decoration: TextDecoration.lineThrough, color: Colors.grey, fontSize: 12)),
                     ],
                   )
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              icon: const Icon(Icons.add_circle, color: AppTheme.primary, size: 30),
              onPressed: () {
                 Navigator.push(context, MaterialPageRoute(builder: (_) => CheckoutScreen(item: item)));
              },
            ),
          )
        ],
      ),
    );
  }
}

class _PartnerDashboard extends StatelessWidget {
  const _PartnerDashboard();

  @override
  Widget build(BuildContext context) {
     final provider = Provider.of<AppProvider>(context);
     // Filter items to show only this partner's items
     final items = provider.availableItems.where((i) => i.partnerId == provider.currentUser?.id).toList();
    
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
           children: [
             Expanded(child: _StatCard(title: "Meals Saved", value: "${items.length * 5}", color: AppTheme.primary)), // Demo logic
             const SizedBox(width: 16),
             Expanded(child: _StatCard(title: "Revenue", value: "₹${provider.activeOrders.fold(0.0, (sum, o) => sum + o.totalPrice).toInt()}", color: AppTheme.secondary)),
           ],
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: "Active Listings"),
        
         if (items.isEmpty) ...[
           const SizedBox(height: 40),
           Center(child: Text("No active listings. Add some!", style: TextStyle(color: AppTheme.textSecondary))),
         ] else ...[
           ...items.map((item) => Padding(
             padding: const EdgeInsets.only(bottom: 16),
             child: _CompactFoodCard(item: item),
           )),
         ]
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _StatCard({required this.title, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
          Text(title, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}
