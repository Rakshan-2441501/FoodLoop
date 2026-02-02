import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:food_loop/core/theme.dart';
import 'package:food_loop/models/data_models.dart';
import 'package:food_loop/providers/app_provider.dart';
import 'package:food_loop/widgets/custom_widgets.dart';
import 'package:provider/provider.dart';
import 'package:food_loop/screens/user/order_tracking_screen.dart';

// --- PROFILE SCREEN ---
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final user = provider.currentUser;

    // Safety check
    if (user == null) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppTheme.primary.withOpacity(0.1),
                      child: Text(
                        user.name.substring(0, 1).toUpperCase(),
                         style: const TextStyle(fontSize: 40, color: AppTheme.primary, fontWeight: FontWeight.bold),
                      ),
                    ).animate().scale(),
                    const SizedBox(height: 16),
                    Text(
                      user.name,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      user.role == UserRole.buyer ? "Food Waste Warrior" : "Sustainability Partner",
                      style: const TextStyle(color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              
              _ProfileOption(
                icon: Icons.settings_outlined,
                title: "Settings",
                onTap: () {},
              ),
              _ProfileOption(
                icon: Icons.history_outlined,
                title: "Order History",
                onTap: () {},
              ),
              _ProfileOption(
                icon: Icons.payments_outlined,
                title: "Payment Methods",
                onTap: () {},
              ),
              _ProfileOption(
                icon: Icons.notifications_outlined,
                title: "Notifications",
                onTap: () {},
              ),
              _ProfileOption(
                icon: Icons.logout,
                title: "Log Out",
                onTap: () {
                  provider.logout();
                  // The AuthListener in Main/Home will trigger navigation to Welcome
                  // However, if we preserve history, we should manually pop or push named.
                  // AppProvider clears user -> MainWrapper shows loading or Empty.
                  // MainWrapper detects user==null -> shows error/redirect button.
                  // We should ideally use a global navigation key or just let the user click the "Go to login" if we are defensive.
                  // But nicer UX is:
                  Navigator.of(context).pushNamedAndRemoveUntil('/welcome', (route) => false);
                },
              ),
              
              const SizedBox(height: 20),
              
              const Text(
                "Version 1.0.0",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ProfileOption({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppTheme.textPrimary),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.chevron_right, size: 18),
      onTap: onTap,
    );
  }
}

// --- ACTIVITY / ORDERS SCREEN ---
class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Handling possible null user in list filtering
    final provider = Provider.of<AppProvider>(context);
    final user = provider.currentUser;
    
    if (user == null) return const Center(child: CircularProgressIndicator());

    final orders = provider.activeOrders.where((o) => o.userId == user.id).toList();
    // Sort by recent
    orders.sort((a,b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      appBar: AppBar(title: const Text("My Orders")),
      body: orders.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  const Text("No active orders"),
                  const SizedBox(height: 8),
                  const Text("Go rescue some food!", style: TextStyle(color: AppTheme.primary)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: CleanCard(
                    onTap: () {
                       Navigator.push(context, MaterialPageRoute(builder: (_) => OrderTrackingScreen(orderId: order.id)));
                    },
                    child: Row(
                      children: [
                         Container(
                           width: 80,
                           height: 80,
                           decoration: BoxDecoration(
                             borderRadius: BorderRadius.circular(12),
                             color: AppTheme.primary.withOpacity(0.1),
                             image: order.items.isNotEmpty ? DecorationImage(image: NetworkImage(order.items.first.imageUrl), fit: BoxFit.cover) : null,
                           ),
                           child: order.items.isEmpty ? const Icon(Icons.fastfood, color: AppTheme.primary) : null,
                         ),
                         const SizedBox(width: 16),
                         Expanded(
                           child: Column(
                             crossAxisAlignment: CrossAxisAlignment.start,
                             children: [
                               Text("Order #${order.id.substring(order.id.length - 4)}", style: const TextStyle(fontWeight: FontWeight.bold)),
                               Text("${order.items.length} Items • ₹${order.totalPrice.toStringAsFixed(0)}", style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                               const SizedBox(height: 8),
                               StatusBadge(text: order.status.name.toUpperCase(), color: _getStatusColor(order.status)),
                             ],
                           ),
                         ),
                         const Icon(Icons.chevron_right, color: Colors.grey),
                      ],
                    ),
                  ),
                ).animate().slideX();
              },
            ),
    );
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending: return Colors.orange;
      case OrderStatus.accepted: return Colors.blue;
      case OrderStatus.preparing: return Colors.purple;
      case OrderStatus.ready: return Colors.green;
      case OrderStatus.outForDelivery: return Colors.teal;
      case OrderStatus.completed: return Colors.grey;
      case OrderStatus.cancelled: return Colors.red;
    }
  }
}
