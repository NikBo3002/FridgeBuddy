import 'package:flutter/material.dart';
import 'package:fridge_buddy/l10n/app_localizations.dart';
import '../services/fridge_service.dart';
import '../models/ingredient_model.dart';

class EditFridgeItemScreen extends StatefulWidget {
  final String userId;
  final String section;
  final String documentId;
  final Ingredient initialIngredient;

  const EditFridgeItemScreen({
    super.key,
    required this.userId,
    required this.section,
    required this.documentId,
    required this.initialIngredient,
  });

  @override
  _EditFridgeItemScreenState createState() => _EditFridgeItemScreenState();
}

class _EditFridgeItemScreenState extends State<EditFridgeItemScreen> {
  final FridgeService _fridgeService = FridgeService();
  late TextEditingController _nameController;
  late TextEditingController _expirationController;
  late TextEditingController _additionalController;
  String? _selectedIcon;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialIngredient.name);
    _expirationController = TextEditingController(text: widget.initialIngredient.expirationDate);
    _additionalController = TextEditingController(text: widget.initialIngredient.additionalInfo);
    _selectedIcon = widget.initialIngredient.icon;
  }

  Future<void> _saveChanges() async {
    if (_nameController.text.isEmpty || _expirationController.text.isEmpty) {
      setState(() => _errorMessage = AppLocalizations.translate('itemOptions', context) ?? 'Please fill all required fields.');
      return;
    }

    try {
      final updatedIngredient = Ingredient(
        name: _nameController.text,
        expirationDate: _expirationController.text,
        additionalInfo: _additionalController.text,
        icon: _selectedIcon,
      );
      await _fridgeService.updateIngredient(
        widget.userId,
        widget.section,
        widget.documentId,
        updatedIngredient,
      );
      Navigator.pop(context, true); // Return true to indicate success
    } catch (e) {
      setState(() => _errorMessage = AppLocalizations.translate('itemOptionsFailed', context) ?? 'Failed to save changes: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> _iconOptions = [
    "apple.png",
    "butter.png",
    "carrot.png",
    "cheese.png",
    "cucumber.png",
    "eggs.png",
    "lettuce.png",
    "milk.png",
    "strawberry.png",
    "yogurt.png",
    "orange-juice.png",
    "tomato.png",
    "bread.png",
    "grapes.png",
    "wine-bottle.png",
    "fish.png",
    "green-pea.png",
    "chicken-leg.png",
    "meat.png",
    "pizza.png",
  ];

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.translate('editItem', context) ?? 'Edit Item')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: AppLocalizations.translate('itemName', context) ?? 'Item Name'),
            ),
            TextField(
              controller: _expirationController,
              decoration: InputDecoration(labelText: AppLocalizations.translate('expirationDate', context) ?? 'Expiration Date (YYYY-MM-DD)'),
            ),
            TextField(
              controller: _additionalController,
              decoration: InputDecoration(labelText: AppLocalizations.translate('additionalInfo', context) ?? 'Additional Info'),
            ),
            DropdownButtonFormField<String>(
              value: _selectedIcon,
              hint: Text(AppLocalizations.translate('selectIcon', context) ?? 'Select Icon'),
              items: [
                DropdownMenuItem(value: null, child: Text(AppLocalizations.translate('none', context) ?? 'None')),
                ..._iconOptions.map((icon) => DropdownMenuItem(
                      value: icon,
                      child: Row(
                        children: [
                          Image.asset('assets/images/$icon', width: 20, height: 20),
                          const SizedBox(width: 8),
                          Text(icon.replaceAll('.png', '')),
                        ],
                      ),
                    )),
              ],
              onChanged: (value) {
                setState(() => _selectedIcon = value);
              },
              decoration: InputDecoration(labelText: AppLocalizations.translate('icon', context) ?? 'Icon'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue
              ),
              onPressed: _saveChanges,
              child: Text(AppLocalizations.translate('save', context) ?? 'Save', style: TextStyle(color: Colors.white),),
            ),
            if (_errorMessage.isNotEmpty)
              Text(
                _errorMessage,
                style: const TextStyle(color: Colors.red),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _expirationController.dispose();
    _additionalController.dispose();
    super.dispose();
  }
}