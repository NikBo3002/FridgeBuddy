import 'package:flutter/material.dart';
import 'package:fridge_buddy/l10n/app_localizations.dart';
import '../services/fridge_service.dart';

class AddFridgeItemScreen extends StatefulWidget {
  final String userId;

  const AddFridgeItemScreen({super.key, required this.userId});

  @override
  _AddFridgeItemScreenState createState() => _AddFridgeItemScreenState();
}

class _AddFridgeItemScreenState extends State<AddFridgeItemScreen> {
  final FridgeService _fridgeService = FridgeService();
  final _nameController = TextEditingController();
  DateTime? _selectedDate; // Nullable to handle no selection
  final _additionalController = TextEditingController();
  String _selectedSection = 'fridge';
  String? _selectedIcon;
  String _errorMessage = '';

  // List of available icon asset names (update based on your assets)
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

  Future<void> _addItem() async {
    if (_nameController.text.isEmpty || _selectedDate == null) {
      setState(() => _errorMessage = AppLocalizations.translate('itemOptions', context) ?? 'Please fill all required fields.');
      return;
    }

    try {
      await _fridgeService.addIngredient(
        widget.userId,
        _selectedSection,
        _nameController.text,
        _selectedDate!.toIso8601String().split('T')[0], // Format as YYYY-MM-DD
        _additionalController.text,
        _selectedIcon,
      );
      Navigator.pop(context, true); // Return true to indicate success
    } catch (e) {
      setState(() => _errorMessage = AppLocalizations.translate('itemOptionsFailed', context) ?? 'Failed to add item: $e');
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.translate('addItem', context) ?? 'Add Item')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: _selectedSection,
              items: [
                DropdownMenuItem(value: 'fridge', child: Text(AppLocalizations.translate('fridge', context) ?? 'Fridge')),
                DropdownMenuItem(value: 'freezer', child: Text(AppLocalizations.translate('freezer', context) ?? 'Freezer')),
              ],
              onChanged: (value) {
                setState(() => _selectedSection = value!);
              },
              decoration: InputDecoration(labelText: AppLocalizations.translate('section', context) ?? 'Section'),
            ),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: AppLocalizations.translate('itemName', context) ?? 'Item Name'),
            ),
            const SizedBox(height: 16.0),
            TextField(
              controller: TextEditingController(
                text: _selectedDate == null
                    ? ''
                    : _selectedDate!.toLocal().toString().split(
                        ' ',
                      )[0], // Display YYYY-MM-DD
              ),
              readOnly: true,
              decoration: InputDecoration(
                labelText: AppLocalizations.translate('expirationDate', context) ?? 'Expiration Date',
                suffixIcon: Icon(
                  Icons.calendar_today,
                ), // Calendar icon as a hint
              ),
              onTap: _selectDate,
            ),
            TextField(
              controller: _additionalController,
              decoration: InputDecoration(
                labelText: AppLocalizations.translate('additionalInfo', context) ?? 'Additional Info',
              ),
            ),
            DropdownButtonFormField<String>(
              value: _selectedIcon,
              hint: Text(AppLocalizations.translate('selectIcon', context) ?? 'Select Icon'),
              items: [
                const DropdownMenuItem(value: null, child: Text('None')),
                ..._iconOptions.map(
                  (icon) => DropdownMenuItem(
                    value: icon,
                    child: Row(
                      children: [
                        Image.asset(
                          'assets/images/$icon',
                          width: 20,
                          height: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(icon.replaceAll('.png', '')),
                      ],
                    ),
                  ),
                ),
              ],
              onChanged: (value) {
                setState(() => _selectedIcon = value);
              },
              decoration: InputDecoration(labelText: AppLocalizations.translate('icon', context) ?? 'Icon'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              onPressed: _addItem,
              child: Text(AppLocalizations.translate('add', context) ?? 'Add', style: TextStyle(color: Colors.white)),
            ),
            if (_errorMessage.isNotEmpty)
              Text(_errorMessage, style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _additionalController.dispose();
    super.dispose();
  }
}
