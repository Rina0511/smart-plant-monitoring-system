import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import 'dashboard_screen.dart'; 

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  
  bool _isLoading = false;
  bool _isLoginMode = true;

  Future<void> _resetPassword() async {
    if (_emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter email first."), backgroundColor: Colors.orange));
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: _emailController.text.trim());
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("A password reset link has been sent to your email.."), backgroundColor: Colors.green));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Email not found."), backgroundColor: Colors.red));
    }
  }

  Future<void> _submitAuth() async {
    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true); 
    
    try {
      if (_isLoginMode) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        if (mounted) Navigator.of(context).pushReplacementNamed('/dashboard');
      } else {
        UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        if (userCredential.user != null) {
          await FirestoreService().createInitialUserData(
            userCredential.user!.uid, 
            _emailController.text.trim(),
            _nameController.text.trim(), 
            _phoneController.text.trim()
          );
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Account created successfully!"), backgroundColor: Colors.green));
          Navigator.of(context).pushReplacementNamed('/dashboard');
        }
      }
    } on FirebaseAuthException catch (e) {
      String message = "An error occurred.";
      if (e.code == 'user-not-found') message = "Email is not in the system.";
      else if (e.code == 'wrong-password') message = "Wrong password.";
      else if (e.code == 'email-already-in-use') message = "Email is already in use.";
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: _isLoginMode ? Colors.green.shade50 : Colors.blue.shade50, shape: BoxShape.circle),
                child: Icon(_isLoginMode ? Icons.local_florist : Icons.person_add, size: 80, color: _isLoginMode ? Colors.green.shade700 : Colors.blue.shade700),
              ),
              const SizedBox(height: 20),
              Text(_isLoginMode ? "Welcome Back!" : "Register New Account", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: _isLoginMode ? Colors.green.shade800 : Colors.blue.shade800)),
              const SizedBox(height: 40),

              if (!_isLoginMode) ...[
                TextField(controller: _nameController, decoration: InputDecoration(labelText: "Full Name", prefixIcon: const Icon(Icons.person_outline), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                const SizedBox(height: 16),
                TextField(controller: _phoneController, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: "No. Telephone", prefixIcon: const Icon(Icons.phone_android), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                const SizedBox(height: 16),
              ],

              TextField(controller: _emailController, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: "Email", prefixIcon: const Icon(Icons.email_outlined), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
              const SizedBox(height: 16),
              TextField(controller: _passwordController, obscureText: true, decoration: InputDecoration(labelText: "Password", prefixIcon: const Icon(Icons.lock_outline), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
              
              // BUTTON LUPA PASSWORD
              if (_isLoginMode)
                Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _resetPassword, child: const Text("Forgot Password?", style: TextStyle(fontWeight: FontWeight.bold)))),

              const SizedBox(height: 20),
              SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: _isLoading ? null : _submitAuth, style: ElevatedButton.styleFrom(backgroundColor: _isLoginMode ? Colors.green.shade700 : Colors.blue.shade700, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : Text(_isLoginMode ? "Log In" : "Register here", style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)))),
              
              const SizedBox(height: 20),
              TextButton(onPressed: () => setState(() => _isLoginMode = !_isLoginMode), child: RichText(text: TextSpan(text: _isLoginMode ? "Don't have an account yet? " : "Already have an account? ", style: const TextStyle(color: Colors.grey), children: [TextSpan(text: _isLoginMode ? "Register here" : "Log In", style: TextStyle(color: _isLoginMode ? Colors.green : Colors.blue, fontWeight: FontWeight.bold))]))),
            ],
          ),
        ),
      ),
    );
  }
}