import 'package:flutter/material.dart';

class AppLocalizations {
  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('en', ''), // English
    Locale('hr', ''), // Croatian
  ];

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'profile': 'Profile',
      'email': 'Email',
      'pasword': 'Password',
      'passwordLength': 'Password must be at least 6 characters long.',
      'authenticationFailed': 'Authentication failed. Please try again.',
      'needAccount': 'Need an account? Sign Up',
      'haveAccount': 'Have an account? Login',
      'changePassword': 'Change Password',
      'currentPassword': 'Current Password',
      'newPassword': 'New Password',
      'change': 'Change Password',
      'logOut': 'Log Out',
      'settings': 'Settings',
      'language': 'Language',
      'selectLanguage': 'Select Language',
      'english': 'English',
      'croatian': 'Croatian',
      'fridgeFreezer': 'Fridge & Freezer',
      'shoppingList': 'Shopping List',
      'recipes': 'Recipes',
      'addItem': 'Add Item',
      'searchRecipes': 'Search recipes...',
      'recipeDetails': 'Recipe Details',
      'ingredients': 'Ingredients',
      'instructions': 'Instructions',
      'noItemsFound': 'No items found.',
      'itemOptions': 'Item Options',
      'edit': 'Edit',
      'delete': 'Delete',
      'cancel': 'Cancel',
      'save': 'Save',
      'pleaseLogin': 'Please log in to access this feature.',
      'itemName': 'Item Name',
      'expirationDate': 'Expiration Date',
      'additionalInfo': 'Additional Info',
      'selectIcon': 'Select Icon',
      'icon': 'Icon',
      'none': 'None',
      'section': 'Section',
      'fridge': 'Fridge',
      'editItem': 'Edit Item',
      'itemOptionsFailed': 'Failed to perform item operation.',
      'freezer':'Freezer',
      'add':'Add',

    },
    'hr': {
      'profile': 'Profil',
      'email': 'E-pošta',
      'pasword': 'Lozinka',
      'passwordLength': 'Lozinka mora imati najmanje 6 znakova.',
      'authenticationFailed': 'Autentifikacija nije uspjela. Molimo pokušajte ponovno.',
      'needAccount': 'Trebate račun? Prijava',
      'haveAccount': 'Imate račun? Prijava',
      'changePassword': 'Promijeni Lozinku',
      'currentPassword': 'Trenutna Lozinka',
      'newPassword': 'Nova Lozinka',
      'change': 'Promijeni Lozinku',
      'logOut': 'Odjava',
      'settings': 'Postavke',
      'language': 'Jezik',
      'selectLanguage': 'Odaberi Jezik',
      'english': 'Engleski',
      'croatian': 'Hrvatski',
      'fridgeFreezer': 'Frizider & Zamrzivač',
      'shoppingList': 'Popis za kupnju',
      'recipes': 'Recepti',
      'addItem': 'Dodaj Stavku',
      'searchRecipes': 'Pretraži recepte...',
      'recipeDetails': 'Detalji Recepta',
      'ingredients': 'Sastojci',
      'instructions': 'Upute',
      'noItemsFound': 'Nema pronađenih stavki.',
      'itemOptions': 'Opcije Stavke',
      'edit': 'Uredi',
      'delete': 'Izbriši',
      'cancel': 'Otkaži',
      'save': 'Spremi',
      'pleaseLogin': 'Molimo prijavite se za pristup ovoj značajci.',
      'itemName': 'Naziv Stavke',
      'expirationDate': 'Datum Isteka',
      'additionalInfo': 'Dodatne Informacije',
      'selectIcon': 'Odaberi Ikonu',
      'icon': 'Ikona',
      'none': 'Nema',
      'section': 'Odjeljak',
      'fridge': 'Frizider',
      'editItem': 'Uredi Stavku',
      'itemOptionsFailed': 'Neuspjela operacija stavke.',
      'add':'Dodaj',
      'freezer':'Zamrzivač',

    },
  };

  static String? translate(String key, BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return _localizedValues[locale]?[key] ?? _localizedValues['en']?[key];
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'hr'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations();
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}