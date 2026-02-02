import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:food_loop/core/theme.dart';
import 'package:food_loop/models/data_models.dart';
import 'package:food_loop/providers/app_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

class OrderTrackingScreen extends StatefulWidget {
  final String orderId;
  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  
  // Demo Coordinates (Bangalore)
  static const LatLng _partnerLoc = LatLng(12.9720, 77.5950);
  static const LatLng _userLoc = LatLng(12.9600, 77.5800);
  
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  
  Timer? _simulationTimer;
  double _currentLat = _partnerLoc.latitude;
  double _currentLng = _partnerLoc.longitude;
  double _fraction = 0.0;
  String _etaText = "15 mins";

  @override
  void initState() {
    super.initState();
    _setupMap();
    _startSimulation();
  }
  
  @override
  void dispose() {
    _simulationTimer?.cancel();
    super.dispose();
  }

  void _setupMap() {
    _updateMarkersAndPolylines();
  }

  void _updateMarkersAndPolylines() {
    final driverPos = LatLng(_currentLat, _currentLng);

    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId('partner'), 
          position: _partnerLoc, 
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: const InfoWindow(title: 'Restaurant')
        ),
        Marker(
          markerId: const MarkerId('user'), 
          position: _userLoc, 
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure), 
          infoWindow: const InfoWindow(title: 'You')
        ),
        if (_fraction > 0)
          Marker(
            markerId: const MarkerId('driver'),
            position: driverPos,
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
            infoWindow: const InfoWindow(title: 'Valet'),
            rotation: 180, 
            anchor: const Offset(0.5, 0.5),
            zIndex: 2.0,
          ),
      };

      _polylines = {
        Polyline(
          polylineId: const PolylineId('remaining'),
          points: [driverPos, _userLoc],
          color: Colors.grey.withOpacity(0.5),
          width: 5,
          patterns: [PatternItem.dash(10), PatternItem.gap(10)],
        ),
        Polyline(
          polylineId: const PolylineId('traversed'),
          points: [_partnerLoc, driverPos],
          color: AppTheme.primary,
          width: 5,
        )
      };
    });
  }

  void _startSimulation() {
    _simulationTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
        if (!mounted) return;
        final provider = Provider.of<AppProvider>(context, listen: false);
        
        try {
           final order = provider.activeOrders.firstWhere((o) => o.id == widget.orderId);
           
           if (order.status == OrderStatus.outForDelivery && _fraction < 1.0) {
              _fraction += 0.002; 
              
              _currentLat = _partnerLoc.latitude + (_userLoc.latitude - _partnerLoc.latitude) * _fraction;
              _currentLng = _partnerLoc.longitude + (_userLoc.longitude - _partnerLoc.longitude) * _fraction;
              
              final remainingMins = (15 * (1 - _fraction)).toInt();
              _etaText = "$remainingMins mins";

              _updateMarkersAndPolylines();
              
              if (timer.tick % 50 == 0) { // Sync every 5 seconds roughly (50 * 100ms)
                provider.updateDeliveryLocation(widget.orderId, _currentLat, _currentLng);
              }
           }
        } catch (e) {
          // Order not found in active list yet (loading?)
        }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. FULL SCREEN MAP
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(12.9660, 77.5875),
              zoom: 13.5,
              tilt: 45, 
            ),
            markers: _markers,
            polylines: _polylines,
            mapToolbarEnabled: false,
            zoomControlsEnabled: false,
            compassEnabled: false,
            onMapCreated: (c) => _controller.complete(c),
          ),
          
          // 2. TOP GRADIENT & BACK BUTTON
          Positioned(
            top: 0, left: 0, right: 0,
            child: Container(
              height: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                )
              ),
              child: SafeArea(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
            ),
          ),

          // 3. DRAGGABLE BOTTOM SHEET
          DraggableScrollableSheet(
            initialChildSize: 0.45,
            minChildSize: 0.4,
            maxChildSize: 0.8,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 5)]
                ),
                child: Consumer<AppProvider>(
                  builder: (context, provider, _) {
                    Order? order;
                    try {
                      order = provider.activeOrders.firstWhere((o) => o.id == widget.orderId);
                    } catch (_) {
                       return const Center(child: Padding(padding: EdgeInsets.only(top: 50), child: CircularProgressIndicator()));
                    }
                    
                    return SingleChildScrollView(
                      controller: scrollController,
                      child: Column(
                        children: [
                          // Handle
                          Center(
                            child: Container(
                              margin: const EdgeInsets.only(top: 12),
                              width: 40, height: 4,
                              decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
                            ),
                          ),
                          
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // ETA HEADER
                                Row(
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          order.status == OrderStatus.outForDelivery ? "Arriving in $_etaText" : "Order ${order.status.name}",
                                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          order.status == OrderStatus.outForDelivery ? "Your food is on the way!" : "We're handling your order.",
                                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                                        ),
                                      ],
                                    ),
                                    const Spacer(),
                                    Container(
                                       padding: const EdgeInsets.all(12),
                                       decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), shape: BoxShape.circle),
                                       child: const Icon(Icons.delivery_dining, color: AppTheme.primary, size: 28),
                                    ).animate(onPlay: (c) => c.repeat()).shake().scale()
                                  ],
                                ),
                                const Divider(height: 40),
                                
                                // DRIVER INFO (Only if assigned)
                                if (order.deliveryAgent != null) ...[
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[50], 
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: Colors.grey[200]!)
                                    ),
                                    child: Row(
                                      children: [
                                        const CircleAvatar(
                                          radius: 28,
                                          backgroundImage: NetworkImage("https://randomuser.me/api/portraits/men/32.jpg"),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(order.deliveryAgent!.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  const Icon(Icons.star, size: 14, color: Colors.amber),
                                                  const SizedBox(width: 4),
                                                  const Text("4.9", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                    decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(4)),
                                                    child: const Text("Vaccinated", style: TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold))
                                                  )
                                                ],
                                              )
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () {}, 
                                          icon: const CircleAvatar(backgroundColor: AppTheme.primary, child: Icon(Icons.phone, color: Colors.white, size: 20))
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                ],

                                // TIMELINE
                                const Text("Live Updates", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const SizedBox(height: 16),
                                _buildTimelineStep("Order Confirmed", "Your order has been received", order.status.index >= OrderStatus.accepted.index, isFirst: true),
                                _buildTimelineStep("Partner is Preparing", "Your food is being packed", order.status.index >= OrderStatus.preparing.index),
                                _buildTimelineStep("Valet Assigned", "${order.deliveryAgent?.name ?? 'Driver'} is on the way", order.status.index >= OrderStatus.ready.index),
                                _buildTimelineStep("Out for Delivery", "Look out for your valet!", order.status.index >= OrderStatus.outForDelivery.index, isLast: true),

                                const SizedBox(height: 40),
                                
                                // ORDER SUMMARY (Collapsed)
                                ExpansionTile(
                                  title: const Text("Order Summary"),
                                  children: order.items.map((i) => ListTile(
                                    title: Text(i.title),
                                    trailing: Text("1x  ₹${i.discountedPrice.toInt()}"),
                                  )).toList(),
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineStep(String title, String subtitle, bool isActive, {bool isFirst = false, bool isLast = false}) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline Line
          Column(
            children: [
              if (!isFirst) Container(width: 2, height: 10, color: isActive ? AppTheme.primary :Colors.grey[200]),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 2),
                width: 12, height: 12,
                decoration: BoxDecoration(
                  color: isActive ? AppTheme.primary : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: isActive ? AppTheme.primary : Colors.grey[300]!, width: 2)
                ),
              ),
              if (!isLast) Expanded(child: Container(width: 2, color: isActive ? AppTheme.primary : Colors.grey[200])),
            ],
          ),
          const SizedBox(width: 16),
          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: isActive ? Colors.black : Colors.grey)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
