import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

class SettingsScreen extends StatefulWidget {
  final Function(Locale)? setLocale;

  const SettingsScreen({super.key, this.setLocale});

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selectedLanguage = 'en'; // Default, will be updated based on locale

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Update _selectedLanguage based on the current app locale
    final currentLocale = Localizations.localeOf(context).languageCode;
    setState(() {
      _selectedLanguage = currentLocale;
    });
    print('SettingsScreen initialized with locale: $currentLocale'); // Debug log
  }

  @override
  Widget build(BuildContext context) {
    print('Current locale in build: ${Localizations.localeOf(context).languageCode}'); // Debug log
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text(
          AppLocalizations.translate('settings', context)!,
          style: const TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.translate('language', context)!,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            DropdownButton<String>(
              value: _selectedLanguage,
              items: [
                DropdownMenuItem(
                  value: 'en',
                  child: Text(AppLocalizations.translate('english', context)!),
                ),
                DropdownMenuItem(
                  value: 'hr',
                  child: Text(AppLocalizations.translate('croatian', context)!),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedLanguage = value;
                  });
                  widget.setLocale?.call(Locale(value));
                  print('Language changed to: $value'); // Debug log
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}