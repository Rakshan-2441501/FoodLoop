import 'package:flutter/material.dart';
import 'package:food_loop/core/theme.dart';
import 'package:food_loop/models/data_models.dart';
import 'package:food_loop/providers/app_provider.dart';
import 'package:food_loop/screens/home_screen.dart';
import 'package:food_loop/screens/secondary_screens.dart';
import 'package:food_loop/screens/partner/add_item_screen.dart';
import 'package:provider/provider.dart';

class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    // Auth Loading Check
    if (provider.currentUser == null) {
      if (provider.isLoading) {
         return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppTheme.primary)));
      }
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Session Expired"),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/welcome'), 
                child: const Text("Go to Login")
              )
            ],
          ),
        ),
      );
    }

    final isBuyer = provider.currentUser!.role == UserRole.buyer;

    final List<Widget> pages = isBuyer
        ? [
            const HomeContent(),
            const Center(child: Text("Map / Explore (Coming Soon)")), 
            const ActivityScreen(),
            const ProfileScreen(),
          ]
        : [
             const HomeContent(), // Re-using HomeContent? No, Partner needs PartnerDashboard.
             // Wait, HomeContent in home_screen.dart switches based on role.
             // Let's check home_screen.dart. 
             // Yes: `isBuyer ? _BuyerFeed(...) : const _PartnerDashboard(),`
             // So modifying this logic below is redundant or needs to be aligned.
             // If HomeContent handles differentiation, we can use it. 
             // HOWEVER, PartnerDashboard is usually the "Home" for a partner.
             // In the pages list, index 0 is Home.
             
             const HomeContent(),
             const AddItemScreen(),
             const ProfileScreen(),
          ];

    final List<BottomNavigationBarItem> navItems = isBuyer
        ? [
            const BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: "Home"),
            const BottomNavigationBarItem(icon: Icon(Icons.map_outlined), activeIcon: Icon(Icons.map), label: "Explore"),
            const BottomNavigationBarItem(icon: Icon(Icons.shopping_bag_outlined), activeIcon: Icon(Icons.shopping_bag), label: "Activity"),
            const BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: "Profile"),
          ]
        : [
            const BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: "Dashboard"),
            const BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), activeIcon: Icon(Icons.add_circle), label: "Add Food"),
            const BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: "Profile"),
          ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
           boxShadow: [
             BoxShadow(
               color: Colors.black.withOpacity(0.05),
               blurRadius: 20,
               offset: const Offset(0, -5),
             ),
           ]
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: navItems,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppTheme.primary,
          unselectedItemColor: AppTheme.textSecondary,
          showUnselectedLabels: true,
        ),
      ),
    );
  }
}
