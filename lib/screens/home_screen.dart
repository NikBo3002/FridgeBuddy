import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fridge_buddy/l10n/app_localizations.dart';
import 'package:fridge_buddy/screens/fridge_screen.dart';
import 'package:fridge_buddy/screens/settings_screen.dart';
import 'package:fridge_buddy/screens/shopping_list_screen.dart';
import 'package:fridge_buddy/screens/recipes_screen.dart';
import 'package:fridge_buddy/screens/profile_screen.dart';

// Update HomeScreen to accept setLocale callback
class HomeScreen extends StatefulWidget {
  final Function(Locale)? setLocale;

  const HomeScreen({super.key, this.setLocale});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  late List<Widget> _screens;
  final List<Map<String, dynamic>> _appBarData = [
    {'title': 'fridgeFreezer', 'icon': Icons.kitchen},
    {'title': 'shoppingList', 'icon': Icons.list},
    {'title': 'recipes', 'icon': Icons.restaurant},
    {'title': 'profile', 'icon': Icons.person},
  ];

  @override
  void initState() {
    super.initState();
    _screens = [
      const FridgeScreen(userId: ''), // Initial placeholder
      const ShoppingListScreen(),
      const RecipesScreen(),
      const ProfileScreen(),
    ];
    _updateUserId();
  }

  Future<void> _updateUserId() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && mounted) {
      setState(() {
        _screens[0] = FridgeScreen(userId: user.uid);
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
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text(
          AppLocalizations.translate(_appBarData[_selectedIndex]['title'], context)!,
          style: const TextStyle(color: Colors.white),
        ),
        leading: Icon(_appBarData[_selectedIndex]['icon'], color: Colors.white),
        actions: _selectedIndex == 3
            ? [
                IconButton(
                  icon: const Icon(Icons.settings, color: Colors.white),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => SettingsScreen(setLocale: widget.setLocale)),
                    );
                  },
                ),
              ]
            : null,
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        showSelectedLabels: false,
        showUnselectedLabels: false,
        backgroundColor: Colors.blue,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.kitchen, color: Colors.white),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list, color: Colors.white),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant, color: Colors.white),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person, color: Colors.white),
            label: '',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}