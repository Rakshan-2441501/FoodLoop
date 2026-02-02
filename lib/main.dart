import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:food_loop/core/theme.dart';
import 'package:food_loop/providers/app_provider.dart';
import 'package:food_loop/screens/welcome_screen.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:food_loop/firebase_options.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const FoodLoopApp());
}

class FoodLoopApp extends StatelessWidget {
  const FoodLoopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      ).timeout(const Duration(seconds: 10), onTimeout: () {
         throw "Initialization timed out. Please check your internet connection.";
      }),
      builder: (context, snapshot) {
        // ERROR STATE
        if (snapshot.hasError) {
          return MaterialApp(
            home: Scaffold(
              backgroundColor: Colors.white,
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                       const Icon(Icons.error_outline, color: Colors.red, size: 60),
                       const SizedBox(height: 20),
                       const Text("Startup Error", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                       const SizedBox(height: 10),
                       Text("${snapshot.error}", textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
                       const SizedBox(height: 30),
                       ElevatedButton(
                         onPressed: () {
                           // Trigger rebuild? simplified by just asking user to restart
                         }, 
                         child: const Text("Please Restart App")
                       )
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        // LOADING STATE
        if (snapshot.connectionState != ConnectionState.done) {
          return const MaterialApp(
            home: Scaffold(
              backgroundColor: Colors.white,
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: AppTheme.primary),
                    SizedBox(height: 20),
                    Text("Starting FoodLoop...", style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ),
          );
        }

        // APP LOADED
        return MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => AppProvider()),
          ],
          child: MaterialApp(
            title: 'FoodLoop',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            home: const WelcomeScreen(),
            routes: {
              '/welcome': (context) => const WelcomeScreen(),
            },
          ),
        );
      },
    );
  }
}
