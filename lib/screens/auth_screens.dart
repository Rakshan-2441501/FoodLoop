import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:food_loop/core/theme.dart';
import 'package:food_loop/models/data_models.dart';
import 'package:food_loop/screens/admin_screens.dart';
import 'package:food_loop/screens/main_wrapper.dart';
import 'package:food_loop/services/auth_service.dart';


// --- LOGIN SCREEN ---
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final AuthService _auth = AuthService();
  bool _isLoading = false;

  void _login() async {
    setState(() => _isLoading = true);
    
    try {
      final email = _emailController.text.trim();
      final pass = _passController.text.trim();

      if (email.isEmpty || pass.isEmpty) {
         throw "Please fill in all fields";
      }

      // Admin Bypass for Demo (Or real admin check logic)
      if (email == 'admin@foodloop.com' && pass == 'admin123') {
         if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminDashboardScreen()));
         return;
      }

      await _auth.loginWithEmail(email: email, password: pass);
      
      // AuthStateChanges listener in MainWrapper will likely handle routing, 
      // but for explicit flow we navigate manually + sync user data:
      
      // Sync Data (simulate app startup load)
      if (mounted) {
         // Check Role
         // For now, let's just go to MainWrapper, AppProvider will load data
         Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainWrapper()));
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _googleLogin() async {
    setState(() => _isLoading = true);
    try {
      final cred = await _auth.signInWithGoogle(UserRole.buyer); // Default to buyer for social login
      
      if (!mounted) return;
      if (cred == null) {
        // User cancelled
        setState(() => _isLoading = false);
        return;
      }
      
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainWrapper()));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Google Sign In Error: $e"), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _appleLogin() async {
    setState(() => _isLoading = true);
    try {
      final cred = await _auth.signInWithApple(UserRole.buyer);
      
      if (!mounted) return;
      if (cred == null) {
        setState(() => _isLoading = false);
        return;
      }

      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainWrapper()));
    } catch (e) {
      if (mounted) {
        String msg = e.toString();
        if (msg.contains("com.apple.AuthenticationServices.AuthorizationError") || msg.contains("not supported")) {
          msg = "Apple Sign In requires a paid Developer Account. Please use Google or Email.";
        }
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60, height: 60,
                  decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.eco, color: AppTheme.primary, size: 30),
                ).animate().scale(),
                const SizedBox(height: 24),
                const Text("Welcome Back", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)).animate().slideX(),
                const Text("Login with your real account.", style: TextStyle(color: AppTheme.textSecondary, fontSize: 16)).animate().slideX(delay: 200.ms),
                
                const SizedBox(height: 40),
                
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: "Email Address", hintText: "you@example.com",
                    prefixIcon: const Icon(Icons.email_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ).animate().fadeIn(delay: 400.ms),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Password",
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ).animate().fadeIn(delay: 500.ms),
                
                const SizedBox(height: 32),
                
                SizedBox(
                  width: double.infinity, height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _login,
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Login", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ).animate().fadeIn(delay: 600.ms),
                
                const SizedBox(height: 24),
                Center(child: TextButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignUpScreen())),
                  child: RichText(text: const TextSpan(style: TextStyle(color: Colors.black), children: [
                    TextSpan(text: "Don't have an account? "),
                    TextSpan(text: "Sign Up", style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
                  ])),
                )),
                
                const SizedBox(height: 24),
                const Center(child: Text("Or continue with", style: TextStyle(color: Colors.grey))),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                     GestureDetector(
                       onTap: _googleLogin,
                       child: const _SocialBtn(icon: Icons.g_mobiledata, label: "Google"),
                     ),
                     const SizedBox(width: 16),
                     GestureDetector(
                       onTap: _appleLogin,
                       child: const _SocialBtn(icon: Icons.apple, label: "Apple"),
                     ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- SIGN UP SCREEN ---
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _bgKey = GlobalKey<FormState>();
  String _name = '';
  String _email = '';
  String _pass = '';
  UserRole _role = UserRole.buyer;
  bool _isLoading = false;
  final AuthService _auth = AuthService();

  void _signup() async {
    if (!_bgKey.currentState!.validate()) return;
    _bgKey.currentState!.save();
    
    setState(() => _isLoading = true);
    
    try {
      await _auth.signUpWithEmail(email: _email, password: _pass, name: _name, role: _role);
      
      if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Account Created! Logging in...")));
         Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainWrapper()));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Account"), backgroundColor: Colors.white, elevation: 0),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _bgKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               const Text("Join the Loop", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
               const Text("Start saving food today.", style: TextStyle(color: Colors.grey)),
               const SizedBox(height: 32),
               
               TextFormField(
                 decoration: const InputDecoration(labelText: "Full Name", prefixIcon: Icon(Icons.person_outline)),
                 validator: (v) => v!.isEmpty ? "Name required" : null,
                 onSaved: (v) => _name = v!,
               ),
               const SizedBox(height: 16),
               TextFormField(
                 decoration: const InputDecoration(labelText: "Email", prefixIcon: Icon(Icons.email_outlined)),
                 validator: (v) => !v!.contains("@") ? "Invalid email" : null,
                 onSaved: (v) => _email = v!,
               ),
               const SizedBox(height: 16),
               TextFormField(
                 obscureText: true,
                 decoration: const InputDecoration(labelText: "Password", prefixIcon: Icon(Icons.lock_outline)),
                 validator: (v) => v!.length < 6 ? "Password too short" : null,
                 onSaved: (v) => _pass = v!,
               ),
               
               const SizedBox(height: 24),
               const Text("I want to:", style: TextStyle(fontWeight: FontWeight.bold)),
               const SizedBox(height: 8),
               
               Row(
                 children: [
                   Expanded(
                     child: _RoleCard(
                       selected: _role == UserRole.buyer,
                       title: "Buy Food", 
                       icon: Icons.shopping_basket_outlined,
                       onTap: () => setState(() => _role = UserRole.buyer),
                     ),
                   ),
                   const SizedBox(width: 16),
                   Expanded(
                     child: _RoleCard(
                       selected: _role == UserRole.partner,
                       title: "Sell Surplus", 
                       icon: Icons.storefront_outlined,
                       onTap: () => setState(() => _role = UserRole.partner),
                     ),
                   ),
                 ],
               ),
               const SizedBox(height: 32),
               
               SizedBox(
                  width: double.infinity, height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _signup,
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
                    child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Sign Up", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final bool selected;
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _RoleCard({required this.selected, required this.title, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary.withOpacity(0.1) : Colors.white,
          border: Border.all(color: selected ? AppTheme.primary : Colors.grey.shade300, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? AppTheme.primary : Colors.grey, size: 32),
            const SizedBox(height: 8),
            Text(title, style: TextStyle(color: selected ? AppTheme.primary : Colors.grey, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}


class _SocialBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  const _SocialBtn({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 28),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
