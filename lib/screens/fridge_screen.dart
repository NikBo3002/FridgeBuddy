import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fridge_buddy/l10n/app_localizations.dart';
import '../services/fridge_service.dart';
import '../models/ingredient_model.dart';
import 'add_fridge_item_screen.dart';
import 'edit_fridge_item_screen.dart';

class FridgeScreen extends StatefulWidget {
  final String userId;

  const FridgeScreen({super.key, required this.userId});

  @override
  _FridgeScreenState createState() => _FridgeScreenState();
}

class _FridgeScreenState extends State<FridgeScreen> {
  final FridgeService _fridgeService = FridgeService();
  final List<String> sections = ['fridge', 'freezer'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: sections.length,
              itemBuilder: (context, index) {
                final section = sections[index];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        section == 'fridge'
                            ? (AppLocalizations.translate('fridge', context) ?? 'Fridge')
                            : (AppLocalizations.translate('freezer', context) ?? 'Freezer'),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    StreamBuilder<QuerySnapshot>(
                      stream: _fridgeService.getIngredients(
                        widget.userId,
                        section,
                      ),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        if (snapshot.hasError) {
                          return Center(
                            child: Text(AppLocalizations.translate('errorLoadingItems', context) ?? 'Error loading items.'),
                          );
                        }
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return  Center(child: Text(AppLocalizations.translate('noItemsFound', context) ?? 'No items found.'),);
                        }
                        final ingredients = snapshot.data!.docs.map((doc) {
                          return Ingredient.fromJson(
                            doc.data() as Map<String, dynamic>,
                          );
                        }).toList();
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                childAspectRatio: 0.8,
                                crossAxisSpacing: 8.0,
                                mainAxisSpacing: 8.0,
                              ),
                          itemCount: ingredients.length,
                          itemBuilder: (context, index) {
                            final ingredient = ingredients[index];
                            final documentId = snapshot.data!.docs[index].id;
                            return Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.0),
                              ),
                              elevation: 4.0,
                              child: InkWell(
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      backgroundColor: Colors.transparent,
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 8.0,
                                            ),
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.green,
                                                minimumSize: const Size(
                                                  double.infinity,
                                                  50,
                                                ),
                                              ),
                                              onPressed: () {
                                                Navigator.pop(context);
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        EditFridgeItemScreen(
                                                          userId: widget.userId,
                                                          section: section,
                                                          documentId:
                                                              documentId,
                                                          initialIngredient:
                                                              ingredient,
                                                        ),
                                                  ),
                                                ).then((value) {
                                                  if (value == true)
                                                    setState(() {});
                                                });
                                              },
                                              child: Text(
                                                AppLocalizations.translate('edit', context) ?? 'Edit',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 8.0,
                                            ),
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.red,
                                                minimumSize: const Size(
                                                  double.infinity,
                                                  50,
                                                ),
                                              ),
                                              onPressed: () async {
                                                Navigator.pop(context);
                                                await _fridgeService
                                                    .deleteIngredient(
                                                      widget.userId,
                                                      section,
                                                      documentId,
                                                    );
                                                setState(() {});
                                              },
                                              child: Text(
                                                AppLocalizations.translate('delete', context) ?? 'Delete',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      ingredient.icon != null
                                          ? Image.asset(
                                              'assets/images/${ingredient.icon}',
                                              width: 40,
                                              height: 40,
                                            )
                                          : const Icon(
                                              Icons.fastfood,
                                              size: 40,
                                            ),
                                      const SizedBox(height: 8.0),
                                      Text(
                                        'Expires: ${ingredient.expirationDate}',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      const SizedBox(height: 4.0),
                                      Text(
                                        ingredient.name,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
              ),
              onPressed: () async {
                if (FirebaseAuth.instance.currentUser == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                     SnackBar(content: Text(AppLocalizations.translate('pleaseLogin', context) ?? 'Please log in to access this feature.')),
                  );
                  return;
                }
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        AddFridgeItemScreen(userId: widget.userId),
                  ),
                );
                if (result == true) {
                  setState(() {}); // Refresh the screen if an item was added
                }
              },
              child: const Icon(Icons.add, size: 30, color: Colors.white,),
            ),
          ),
        ],
      ),
    );
  }
}
