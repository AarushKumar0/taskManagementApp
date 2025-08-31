import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../data/hive_data_store.dart';
import 'login_screen.dart';
import '../home/home_view.dart';

class SignupScreen extends StatefulWidget {
  final AuthService authService;
  final HiveDataStore dataStore;

  const SignupScreen({
    Key? key,
    required this.authService,
    required this.dataStore,
  }) : super(key: key);

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool _loading = false;
  String? _error;

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    final success = await widget.authService.signup(
      usernameController.text.trim(),
      passwordController.text.trim(),
    );

    setState(() {
      _loading = false;
    });

    if (success) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeView(
            currentUsername: usernameController.text.trim(),
            dataStore: widget.dataStore,
          ),
        ),
      );
    } else {
      setState(() {
        _error = "Username already taken";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121026),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2A2753),
        title: const Text('Sign Up'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        physics: const BouncingScrollPhysics(),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepPurpleAccent.withOpacity(0.8),
                      blurRadius: 24,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(Icons.person_add_alt, size: 64, color: Colors.deepPurpleAccent),
              ),
              const SizedBox(height: 20),
              Text(
                'Create Your Account',
                style: TextStyle(
                  color: Colors.cyanAccent,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Colors.cyanAccent.withOpacity(0.7),
                      blurRadius: 12,
                      offset: const Offset(0, 0),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              TextFormField(
                controller: usernameController,
                style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  labelText: 'Username',
                  labelStyle: const TextStyle(color: Colors.cyanAccent),
                  prefixIcon: const Icon(Icons.person, color: Colors.cyanAccent),
                  filled: true,
                  fillColor: const Color(0xFF252547),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Colors.deepPurpleAccent, width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Colors.cyanAccent, width: 3),
                  ),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Enter username' : null,
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: passwordController,
                obscureText: true,
                style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  labelText: 'Password',
                  labelStyle: const TextStyle(color: Colors.cyanAccent),
                  prefixIcon: const Icon(Icons.lock, color: Colors.cyanAccent),
                  filled: true,
                  fillColor: const Color(0xFF252547),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Colors.deepPurpleAccent, width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Colors.cyanAccent, width: 3),
                  ),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Enter password' : null,
              ),
              const SizedBox(height: 24),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.deepPurpleAccent),
                    )
                  : SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _signup,
                        icon: const Icon(Icons.person_add, color: Colors.white),
                        label: const Text(
                          'Sign Up',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurpleAccent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          shadowColor: Colors.deepPurpleAccent.withOpacity(0.7),
                          elevation: 10,
                        ),
                      ),
                    ),
              const SizedBox(height: 14),
              TextButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LoginScreen(
                        authService: widget.authService,
                        dataStore: widget.dataStore,
                      ),
                    ),
                  );
                },
                child: const Text(
                  "Already have an account? Log in",
                  style: TextStyle(
                    color: Colors.cyanAccent,
                    fontWeight: FontWeight.w600,
                    shadows: [
                      Shadow(
                        color: Colors.cyanAccent,
                        blurRadius: 4,
                        offset: Offset(0, 0),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
