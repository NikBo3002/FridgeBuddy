import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fridge_buddy/l10n/app_localizations.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  _ShoppingListScreenState createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final TextEditingController _itemController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _errorMessage = '';

  // Reference to the shopping list collection for the current user
  CollectionReference get _shoppingListRef => _firestore
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser?.uid)
      .collection('shoppingList');

  @override
  void initState() {
    super.initState();
    // No need for explicit fetch; StreamBuilder handles it
  }

  Future<void> _addItem() async {
    if (_itemController.text.isEmpty) {
      setState(() => _errorMessage = 'Item name cannot be empty.');
      return;
    }
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        setState(() => _errorMessage = 'User not authenticated.');
        return;
      }
      await _shoppingListRef.add({
        'item': _itemController.text,
        'checked': false,
        'timestamp': FieldValue.serverTimestamp(),
      });
      _itemController.clear();
      setState(() => _errorMessage = '');
    } catch (e) {
      setState(() => _errorMessage = 'Failed to add item: $e');
    }
  }

  Future<void> _toggleItem(String documentId, bool currentChecked) async {
    try {
      await _shoppingListRef.doc(documentId).update({'checked': !currentChecked});
    } catch (e) {
      setState(() => _errorMessage = 'Failed to update item: $e');
    }
  }

  Future<void> _removeItem(String documentId) async {
    try {
      await _shoppingListRef.doc(documentId).delete();
    } catch (e) {
      setState(() => _errorMessage = 'Failed to remove item: $e');
    }
  }

  @override
  void dispose() {
    _itemController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _shoppingListRef.orderBy('timestamp', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No items in shopping list'));
                }

                final items = snapshot.data!.docs;
                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final itemData = items[index];
                    final item = itemData['item'] as String;
                    final isChecked = itemData['checked'] as bool;
                    final documentId = itemData.id;
                    return Dismissible(
                      key: Key(documentId),
                      direction: DismissDirection.endToStart,
                      onDismissed: (direction) {
                        _removeItem(documentId);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('$item removed')),
                        );
                      },
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20.0),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      child: ListTile(
                        leading: Checkbox(
                          value: isChecked,
                          onChanged: (value) => _toggleItem(documentId, isChecked),
                        ),
                        title: Text(
                          item,
                          style: TextStyle(
                            decoration: isChecked ? TextDecoration.lineThrough : TextDecoration.none,
                            color: isChecked ? Colors.grey : Colors.black,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _itemController,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.translate('addItem', context) ?? 'Add Item',
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all( Radius.circular(8.0)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  onPressed: _addItem,
                  child: const Icon(Icons.add, color: Colors.white, size: 30,),
                ),
              ],
            ),
          ),
          if (_errorMessage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                _errorMessage,
                style: const TextStyle(color: Colors.red),
              ),
            ),
        ],
      ),
    );
  }
}