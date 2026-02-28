import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:screen_protector/screen_protector.dart'; // ✅ GANTI JADI INI
import '../screens/home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  // --- STATE UNTUK KRITERIA PASSWORD ---
  bool _hasMinLength = false;
  bool _hasUppercase = false;
  bool _hasDigits = false;
  bool _hasSpecialCharacters = false;

  @override
  void initState() {
    super.initState();
    _secureScreen();
  }

  @override
  void dispose() {
    _unsecureScreen();
    super.dispose();
  }

  // ✅ KODE BARU
  Future<void> _secureScreen() async {
    await ScreenProtector.preventScreenshotOn();
  }

  // ✅ KODE BARU
  Future<void> _unsecureScreen() async {
    await ScreenProtector.preventScreenshotOff();
  }

  void _checkPasswordStrength(String password) {
    setState(() {
      _hasMinLength = password.length >= 6;
      _hasUppercase = password.contains(RegExp(r'[A-Z]'));
      _hasDigits = password.contains(RegExp(r'[0-9]'));
      _hasSpecialCharacters = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    });
  }

  double get _strengthProgress {
    int score = 0;
    if (_hasMinLength) score++;
    if (_hasUppercase) score++;
    if (_hasDigits) score++;
    if (_hasSpecialCharacters) score++;
    return score / 4;
  }

  Color get _strengthColor {
    if (_strengthProgress <= 0.25) return Colors.redAccent;
    if (_strengthProgress <= 0.50) return Colors.orangeAccent;
    if (_strengthProgress <= 0.75) return Colors.blueAccent;
    return Colors.greenAccent;
  }

  Future<void> register() async {
    if (!_hasMinLength || !_hasUppercase || !_hasDigits || !_hasSpecialCharacters) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.orange,
          content: Text("Please fulfill all password requirements below."),
        ),
      );
      return;
    }

    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (mounted) {
        await _unsecureScreen();

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
              (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage = "An unexpected error occurred.";
      if (e.code == 'weak-password') errorMessage = 'The password provided is too weak.';
      else if (e.code == 'email-already-in-use') errorMessage = 'An account already exists for that email.';
      else if (e.code == 'invalid-email') errorMessage = 'The email address is not valid.';

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text(errorMessage)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF9B5CFF);
    const darkBgColor = Color(0xFF0E0E14);
    const inputFillColor = Color(0xFF1C1C26);

    final inputDecoration = InputDecoration(
      filled: true,
      fillColor: inputFillColor,
      labelStyle: TextStyle(color: Colors.grey[400]),
      prefixIconColor: Colors.grey[400],
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.withOpacity(0.1), width: 1)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: primaryColor, width: 2)),
    );

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Color(0xFF1A1A2E), darkBgColor],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      Icon(Icons.shield_outlined, size: 70, color: primaryColor.withOpacity(0.8)),
                      const SizedBox(height: 12),
                      const Text("Secure Register", style: TextStyle(fontSize: 26, color: Colors.white, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text("Create a strong password for your account.", style: TextStyle(fontSize: 13, color: Colors.grey[400])),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: Colors.white),
                  decoration: inputDecoration.copyWith(labelText: "Email", prefixIcon: const Icon(Icons.email_outlined)),
                ),
                const SizedBox(height: 20),

                TextField(
                  controller: passwordController,
                  obscureText: !_isPasswordVisible,
                  style: const TextStyle(color: Colors.white),
                  onChanged: _checkPasswordStrength,
                  decoration: inputDecoration.copyWith(
                    labelText: "Password",
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(_isPasswordVisible ? Icons.visibility_rounded : Icons.visibility_off_rounded, color: Colors.grey),
                      onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                      value: _strengthProgress,
                      backgroundColor: inputFillColor,
                      color: _strengthColor,
                      minHeight: 8
                  ),
                ),
                const SizedBox(height: 16),

                const Text("Password Requirements:", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                _buildRequirementRow("At least 6 characters", _hasMinLength),
                _buildRequirementRow("Contains Uppercase Letter (A-Z)", _hasUppercase),
                _buildRequirementRow("Contains Number (0-9)", _hasDigits),
                _buildRequirementRow("Contains Symbol (!@#\$%...)", _hasSpecialCharacters),

                const SizedBox(height: 32),

                ElevatedButton(
                  onPressed: register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text("CREATE ACCOUNT", style: TextStyle(fontWeight: FontWeight.bold)),
                ),

                const SizedBox(height: 24),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text("Already have an account? Login", style: TextStyle(color: Colors.grey[400])),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRequirementRow(String text, bool isMet) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isMet ? Colors.greenAccent : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: isMet ? Colors.transparent : Colors.grey, width: 1.5),
            ),
            child: Icon(Icons.check, size: 10, color: isMet ? Colors.black : Colors.transparent),
          ),
          const SizedBox(width: 10),
          Text(text, style: TextStyle(color: isMet ? Colors.white : Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }
}