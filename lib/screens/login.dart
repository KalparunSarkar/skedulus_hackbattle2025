// screens/login_screen.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:skedulus/firebase/auth_service.dart';
import 'package:skedulus/widgets/rounded_rect.dart';
import 'package:skedulus/screens/get_started.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();

  // Text editing controllers
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _isLogin = true; // Toggle between login and signup
  String _errorMessage = '';

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });

      try {
        User? user;
        if (_isLogin) {
          user = await _authService.signInWithEmailAndPassword(
            _emailController.text,
            _passwordController.text,
          );
        } else {
          user = await _authService.signUpWithEmailAndPassword(
            _emailController.text,
            _passwordController.text,
          );
        }

        if (user != null) {
          // Navigate to home screen or main app
          Navigator.pushReplacementNamed(context, '/getstarted');
        } else {
          setState(() {
            _errorMessage = _isLogin
                ? 'Failed to sign in. Please check your credentials.'
                : 'Failed to create account. Please try again.';
          });
        }
      } catch (e) {
        setState(() {
          _errorMessage = 'An error occurred: $e';
        });
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 236, 168, 53),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 40),

                // Title
                Text(
                  _isLogin ? 'Welcome Back!' : 'Create Account',
                  style: GoogleFonts.caveatBrush(
                    textStyle: TextStyle(color: Colors.black, fontSize: 48),
                  ),
                ),

                SizedBox(height: 8),

                Text(
                  _isLogin
                      ? 'Sign in to continue your journey'
                      : 'Join us to get started',
                  style: GoogleFonts.caveatBrush(
                    textStyle: TextStyle(color: Colors.black54, fontSize: 24),
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 40),

                // Login Form
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Email Field
                      _buildTextField(
                        controller: _emailController,
                        label: 'Email',
                        icon: Icons.email,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your email';
                          }
                          if (!value.contains('@')) {
                            return 'Please enter a valid email';
                          }
                          return null;
                        },
                      ),

                      SizedBox(height: 20),

                      // Password Field
                      _buildTextField(
                        controller: _passwordController,
                        label: 'Password',
                        icon: Icons.lock,
                        obscureText: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your password';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),

                      SizedBox(height: 24),

                      // Error Message
                      if (_errorMessage.isNotEmpty)
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error, color: Colors.red),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _errorMessage,
                                  style: TextStyle(color: Colors.red[800]),
                                ),
                              ),
                            ],
                          ),
                        ),

                      if (_errorMessage.isNotEmpty) SizedBox(height: 16),

                      // Login/Signup Button
                      SizedBox(
                        width: double.infinity,
                        height: 70,
                        child: Stack(
                          children: [
                            CustomPaint(
                              size: Size(double.infinity, 70),
                              painter: RoundedRectanglePainter(
                                Paint()
                                  ..color = const Color.fromARGB(
                                    255,
                                    255,
                                    222,
                                    99,
                                  ),
                                borderRadius: 15,
                              ),
                            ),
                            TextButton(
                              onPressed: _isLoading ? null : _submit,
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(double.infinity, 70),
                              ),
                              child: _isLoading
                                  ? CircularProgressIndicator(
                                      color: Colors.black,
                                    )
                                  : Text(
                                      _isLogin ? 'Sign In' : 'Sign Up',
                                      style: GoogleFonts.caveatBrush(
                                        textStyle: TextStyle(
                                          fontSize: 32,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 20),

                      // Toggle between login and signup
                      TextButton(
                        onPressed: _isLoading
                            ? null
                            : () {
                                setState(() {
                                  _isLogin = !_isLogin;
                                  _errorMessage = '';
                                });
                              },
                        child: Text(
                          _isLogin
                              ? "Don't have an account? Sign Up"
                              : "Already have an account? Sign In",
                          style: GoogleFonts.caveatBrush(
                            textStyle: TextStyle(
                              fontSize: 20,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    required String? Function(String?) validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(15),
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.black54),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }
}
