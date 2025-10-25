import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  String validationMessage = '';

  void registerUser() {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      setState(() => validationMessage = 'Please fill in all fields');
      return;
    }

    if (!email.contains('@')) {
      setState(() => validationMessage = 'Enter a valid email');
      return;
    }

    if (password.length < 6) {
      setState(() => validationMessage = 'Password must be at least 6 characters');
      return;
    }

    if (password != confirmPassword) {
      setState(() => validationMessage = 'Passwords do not match');
      return;
    }

  FirebaseAuth.instance.createUserWithEmailAndPassword(
  email: email,
  password: password,
).then((userCredential) {
  final uid = userCredential.user!.uid;

  FirebaseFirestore.instance.collection('users').doc(uid).set({
    'name': name,
    'email': email,
    'created_at': DateTime.now(),
  }).then((_) {
    // Only navigate if Firestore write is successful
    Navigator.pushReplacementNamed(context, '/home');
  }).catchError((error) {
    // Handle Firestore write errors
    setState(() {
      validationMessage = 'Error saving user data: $error';
    });
    print('Firestore error: $error'); // For debugging
  });
}).catchError((error) {
  // Handle Firebase Auth errors
  String errorMessage = 'Registration failed. Please try again.';
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'email-already-in-use':
        errorMessage = 'The email address is already in use by another account.';
        break;
      case 'invalid-email':
        errorMessage = 'The email address is not valid.';
        break;
      case 'weak-password':
        errorMessage = 'The password is too weak.';
        break;
      case 'operation-not-allowed':
        errorMessage = 'Email/password accounts are not enabled.';
        break;
      default:
        errorMessage = 'An unexpected Firebase authentication error occurred: ${error.message}';
    }
  }
  setState(() {
    validationMessage = errorMessage;
  });
  print('Firebase Auth error: $error'); // For debugging
});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const SizedBox(height: 60),
              const Text("Create Account", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              if (validationMessage.isNotEmpty)
                Text(validationMessage, style: TextStyle(color: Colors.red)),
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(labelText: 'Full Name'),
              ),
              TextFormField(
                controller: emailController,
                decoration: InputDecoration(labelText: 'Email'),
              ),
              TextFormField(
                controller: passwordController,
                decoration: InputDecoration(labelText: 'Password'),
                obscureText: true,
              ),
              TextFormField(
                controller: confirmPasswordController,
                decoration: InputDecoration(labelText: 'Confirm Password'),
                obscureText: true,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: registerUser,
                child: const Text('Sign Up'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Already have an account? Log in'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}