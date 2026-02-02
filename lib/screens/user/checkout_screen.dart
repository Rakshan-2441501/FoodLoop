import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:food_loop/core/theme.dart';
import 'package:food_loop/models/data_models.dart';
import 'package:food_loop/providers/app_provider.dart';
import 'package:food_loop/screens/user/order_tracking_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final FoodItem item; 
  const CheckoutScreen({super.key, required this.item});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  DeliveryType _deliveryType = DeliveryType.pickup;
  final _addressController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isPlacingOrder = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Checkout"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ITEM SUMMARY
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(widget.item.imageUrl, width: 80, height: 80, fit: BoxFit.cover, errorBuilder: (c,e,s) => Container(width: 80, height: 80, color: Colors.grey)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                         Text(widget.item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                         Text(widget.item.partnerName, style: const TextStyle(color: Colors.grey)),
                         const SizedBox(height: 8),
                         Text("₹${widget.item.discountedPrice}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.primary)),
                      ],
                    ),
                  )
                ],
              ),
              const Divider(height: 40),

              // DELIVERY OPTIONS
              const Text("Order Type", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 12),
              
              RadioListTile<DeliveryType>(
                value: DeliveryType.pickup,
                groupValue: _deliveryType,
                title: const Text("NaviGuard (Partner Pickup)"),
                subtitle: const Text("You pick up from the partner location."),
                activeColor: AppTheme.primary,
                onChanged: (val) => setState(() => _deliveryType = val!),
              ),
              RadioListTile<DeliveryType>(
                value: DeliveryType.delivery,
                groupValue: _deliveryType,
                title: const Text("Delivery (Live Tracking)"),
                subtitle: const Text("A volunteer/driver will bring it to you."),
                activeColor: AppTheme.primary,
                onChanged: (val) => setState(() => _deliveryType = val!),
              ),

              if (_deliveryType == DeliveryType.delivery) ...[
                const SizedBox(height: 20),
                const Text("Delivery Address", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    hintText: "Enter full address",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.location_on_outlined)
                  ),
                  maxLines: 2,
                  validator: (v) => v!.isEmpty ? "Address required for delivery" : null,
                ),
              ],

              const SizedBox(height: 40),

              // BILLING
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Subtotal"),
                  Text("₹${widget.item.discountedPrice}"),
                ],
              ),
              const SizedBox(height: 8),
              if (_deliveryType == DeliveryType.delivery)
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Delivery Fee"),
                  Text("₹40"),
                ],
              ),
              const Divider(height: 30),
               Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Total", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  Text("₹${_calculateTotal()}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ],
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isPlacingOrder ? null : _placeOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                  ),
                  child: _isPlacingOrder 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Confirm Order", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  double _calculateTotal() {
    return widget.item.discountedPrice + (_deliveryType == DeliveryType.delivery ? 40 : 0);
  }

  void _placeOrder() async {
    if (_deliveryType == DeliveryType.delivery && !_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isPlacingOrder = true);

    try {
      final provider = Provider.of<AppProvider>(context, listen: false);
      
      final orderId = await provider.createOrder(
        [widget.item], 
        _calculateTotal(),
        _deliveryType,
        _addressController.text,
      );

      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => OrderTrackingScreen(orderId: orderId)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
        setState(() => _isPlacingOrder = false);
      }
    }
  }
}
