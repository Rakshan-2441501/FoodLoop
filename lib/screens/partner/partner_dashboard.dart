import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:food_loop/core/theme.dart';
import 'package:food_loop/providers/app_provider.dart';
import 'package:food_loop/models/data_models.dart';
import 'package:food_loop/screens/partner/add_item_screen.dart';
import 'package:intl/intl.dart';

class PartnerDashboard extends StatelessWidget {
  const PartnerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Partner Dashboard'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {
               // Quick toggle for demo
               // Provider.of<AppProvider>(context, listen: false).switchRole();
            },
          )
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const AddItemScreen()));
        },
        label: const Text('Add Item'),
        icon: const Icon(Icons.add),
        backgroundColor: AppTheme.primary,
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          final orders = provider.activeOrders; // Showing all active orders for demo simplicity
          // In real app, filter by partnerId

          return DefaultTabController(
            length: 2,
            child: Column(
              children: [
                const TabBar(
                  labelColor: AppTheme.primary,
                  unselectedLabelColor: Colors.grey,
                  tabs: [
                    Tab(text: "Active Orders"),
                    Tab(text: "Inventory"),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      // ORDERS TAB
                      orders.isEmpty
                        ? const Center(child: Text("No incoming orders yet."))
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: orders.length,
                            itemBuilder: (context, index) {
                              final order = orders[index];
                              return _OrderCard(order: order);
                            },
                          ),
                      
                      // INVENTORY TAB
                      ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: provider.availableItems.length,
                        itemBuilder: (context, index) {
                          final item = provider.availableItems[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(item.imageUrl, width: 60, height: 60, fit: BoxFit.cover, errorBuilder: (c,e,s) => const Icon(Icons.fastfood)),
                              ),
                              title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text("Price: ₹${item.discountedPrice.toStringAsFixed(0)}"),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () {
                                  // Implementation for delete would go here
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("OrderID: #${order.id.substring(order.id.length - 4)}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(order.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _getStatusColor(order.status))
                  ),
                  child: Text(order.status.name.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _getStatusColor(order.status))),
                )
              ],
            ),
            const Divider(),
            ...order.items.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                   Text("1x", style: const TextStyle(fontWeight: FontWeight.bold)),
                   const SizedBox(width: 8),
                   Expanded(child: Text(item.title)),
                   Text("₹${item.discountedPrice.toStringAsFixed(0)}"),
                ],
              ),
            )),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Total", style: TextStyle(fontWeight: FontWeight.bold)),
                Text("₹${order.totalPrice.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 8),
            Text("Delivery Mode: ${order.deliveryType.name.toUpperCase()}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
            if (order.deliveryAddress.isNotEmpty)
              Text("Address: ${order.deliveryAddress}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
            
            const SizedBox(height: 16),
            _buildActionButtons(context, order),
          ],
        ),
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

  Widget _buildActionButtons(BuildContext context, Order order) {
    final provider = Provider.of<AppProvider>(context, listen: false);
    
    if (order.status == OrderStatus.pending) {
      return Row(
        children: [
          Expanded(child: OutlinedButton(onPressed: () => provider.updateOrderStatus(order.id, OrderStatus.cancelled), child: const Text("Reject"))),
          const SizedBox(width: 12),
          Expanded(child: ElevatedButton(onPressed: () => provider.updateOrderStatus(order.id, OrderStatus.accepted), child: const Text("Accept"))),
        ],
      );
    } else if (order.status == OrderStatus.accepted) {
       return SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => provider.updateOrderStatus(order.id, OrderStatus.preparing), child: const Text("Start Preparing")));
    } else if (order.status == OrderStatus.preparing) {
       return SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => provider.updateOrderStatus(order.id, order.deliveryType == DeliveryType.pickup ? OrderStatus.ready : OrderStatus.ready), child: const Text("Mark Ready")));
    } else if (order.status == OrderStatus.ready) {
       if (order.deliveryType == DeliveryType.delivery) {
          return SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => provider.updateOrderStatus(order.id, OrderStatus.outForDelivery), child: const Text("Handover to Driver")));
       } else {
          return SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => provider.updateOrderStatus(order.id, OrderStatus.completed), child: const Text("Completed (Picked Up)")));
       }
    } else if (order.status == OrderStatus.outForDelivery) {
       return const Center(child: Text("Waiting for Driver Update...", style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey)));
    }
    return const SizedBox();
  }
}
