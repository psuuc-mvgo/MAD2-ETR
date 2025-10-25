import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String validationMessage = '';
  bool isLoading = false;

  void loginUser() async {
  final email = emailController.text.trim();
  final password = passwordController.text.trim();

  if (email.isEmpty || password.isEmpty) {
    setState(() => validationMessage = 'Email and password are required');
    return;
  }

  if (password.length < 6) {
    setState(() => validationMessage = 'Password must be at least 6 characters');
    return;
  }

  setState(() {
    validationMessage = '';
    isLoading = true;
  });

  try {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    Navigator.pushReplacementNamed(context, '/home');
  } on FirebaseAuthException catch (e) {
    print('🔥 FirebaseAuthException code: ${e.code}');
    print('🔥 FirebaseAuthException message: ${e.message}');

    String message;

    // Firebase sometimes returns 'invalid-credential' instead of specific codes
    if (e.code == 'invalid-credential') {
      // Use fetchSignInMethodsForEmail to detect if user exists
      List<String> signInMethods = await FirebaseAuth.instance.fetchSignInMethodsForEmail(email);
      if (signInMethods.isEmpty) {
        message = 'No account found for that email';
      } else {
        message = 'Incorrect password';
      }
    } else {
      switch (e.code) {
        case 'user-not-found':
          message = 'No account found for that email';
          break;
        case 'wrong-password':
          message = 'Incorrect password';
          break;
        case 'invalid-email':
          message = 'Invalid email format';
          break;
        case 'user-disabled':
          message = 'This user has been disabled';
          break;
        default:
          message = 'Authentication error: ${e.message}';
      }
    }

    setState(() {
      validationMessage = message;
      isLoading = false;
    });
  } catch (e) {
    print('❌ Non-auth error: $e');
    setState(() {
      validationMessage = 'Unexpected error: $e';
      isLoading = false;
    });
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: ListView(
          children: [
            const SizedBox(height: 40),
            Center(
              child: Hero(
                tag: 'appLogo',
                child: Image.asset(
                  'assets/logo.png',
                  width: 250,
                  height: 180,
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (validationMessage.isNotEmpty)
              Text(
                validationMessage,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 12),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: isLoading ? null : loginUser,
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Log in'),
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/register'),
              child: const Text('Don’t have an account? Sign up'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
