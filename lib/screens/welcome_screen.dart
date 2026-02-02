import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:food_loop/core/theme.dart';
import 'package:food_loop/screens/auth_screens.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    // Auto navigation after intro sequence (optional, or manual button)
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Animated Background Blobs
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), shape: BoxShape.circle),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(begin: const Offset(1,1), end: const Offset(1.5,1.5), duration: 3.seconds),
          ),
          Positioned(
            bottom: -100,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(color: AppTheme.secondary.withOpacity(0.1), shape: BoxShape.circle),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).moveY(begin: 0, end: -50, duration: 4.seconds),
          ),
          
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  
                  // Custom Logo Composition
                  Stack(
                    alignment: Alignment.center,
                    children: [
                       // Orbit 1
                       Container(
                         width: 140, height: 140,
                         decoration: BoxDecoration(
                           border: Border.all(color: AppTheme.primary.withOpacity(0.3), width: 1.5),
                           shape: BoxShape.circle
                         ),
                       ).animate(onPlay: (c) => c.repeat()).rotate(duration: 8.seconds),
                       
                       // Orbit 2 (Counter)
                       Container(
                         width: 110, height: 110,
                         decoration: BoxDecoration(
                           border: Border.all(color: AppTheme.secondary.withOpacity(0.3), width: 1.5),
                           shape: BoxShape.circle
                         ),
                       ).animate(onPlay: (c) => c.repeat(reverse: false)).rotate(begin: 1.0, end: 0.0, duration: 6.seconds),
                       
                       // Core
                       Container(
                         width: 80, height: 80,
                         decoration: BoxDecoration(
                           color: AppTheme.primary,
                           shape: BoxShape.circle,
                           boxShadow: [
                             BoxShadow(color: AppTheme.primary.withOpacity(0.4), blurRadius: 20, spreadRadius: 5),
                           ]
                         ),
                         child: const Icon(Icons.eco, size: 40, color: Colors.white),
                       ).animate().scale(curve: Curves.elasticOut, duration: 1.seconds),
                    ],
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Title Animation
                  RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 36, fontWeight: FontWeight.bold, color: Colors.black),
                      children: [
                        TextSpan(text: "Food"),
                        TextSpan(text: "Loop", style: TextStyle(color: AppTheme.primary)),
                      ]
                    ),
                  ).animate().fadeIn().moveY(begin: 20),
                  
                  const SizedBox(height: 16),
                  
                  const Text(
                    "Connecting surplus food\nwith hungry hearts.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey, height: 1.5),
                  ).animate().fadeIn(delay: 500.ms),
                  
                  const Spacer(),
                  
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                         Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        elevation: 5,
                        shadowColor: AppTheme.primary.withOpacity(0.4),
                      ),
                      child: const Text("Get Started", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ).animate().fadeIn(delay: 1.seconds).slideY(begin: 1.0, end: 0),
                  
                  const SizedBox(height: 40),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
