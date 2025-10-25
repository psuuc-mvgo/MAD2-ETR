import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kwentoko_app/favorites_screen.dart';
import 'package:kwentoko_app/profile_screen.dart';
import 'package:kwentoko_app/screens/entries_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String userName = '';
  String dailyPrompt = '';
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    fetchUserData();
    loadDailyPrompt();
  }

  // To Get The Username Of The Current Logged In User.
  void fetchUserData() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final snapshot = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final data = snapshot.data();
      if (data != null && data['name'] != null) {
        setState(() {
          userName = data['name'];
        });
      }
    }
  }

  // Load The Prompt From The Firestore Firebase Randomly.
  void loadDailyPrompt() async {
    final promptsSnapshot = await FirebaseFirestore.instance.collection('prompts').get();
    if (promptsSnapshot.docs.isNotEmpty) {
      final randomPrompt = (promptsSnapshot.docs.toList()..shuffle()).first;
      final text = randomPrompt['text'];
      setState(() {
        dailyPrompt = text;
      });
    } else {
      setState(() {
        dailyPrompt = 'Magdagdag ka muna ng writing prompt sa Firestore.';
      });
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _widgetOptions = [
      // Home Content - Index 0
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
        child: ListView(
          children: [
            Text(
              "Magkwento ka muna, ${userName.isNotEmpty ? userName : '...'}!",
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B1B1B),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              elevation: 3,
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  dailyPrompt.isNotEmpty ? '"$dailyPrompt"' : 'Loading prompt...',
                  style: TextStyle(fontSize: 16, color: Colors.grey[800]),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/new-entry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text("Write Story", style: TextStyle(fontSize: 16, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),

      // Entries Content - Index 1
      const EntriesScreen(),

      // Favorites Content - Index 2
      const FavoritesScreen(),

      // Profile Content - Index 3
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFDF7EF),
      body: _widgetOptions[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'Entries'),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: 'Favorites'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
