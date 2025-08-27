import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../l10n/app_localizations.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? _user;
  String _errorMessage = '';
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  bool _isChangingPassword = false;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    try {
      setState(() {
        _user = _auth.currentUser;
        _errorMessage = '';
      });
    } catch (e) {
      setState(() => _errorMessage = 'Failed to load user data: $e');
    }
  }

  Future<void> _changePassword() async {
    if (_currentPasswordController.text.isEmpty || _newPasswordController.text.isEmpty) {
      setState(() => _errorMessage = AppLocalizations.translate('allFieldsRequired', context) ?? 'All fields are required.');
      return;
    }
    if (_newPasswordController.text.length < 6) {
      setState(() => _errorMessage = AppLocalizations.translate('passwordMinLength', context) ?? 'New password must be at least 6 characters.');
      return;
    }

    setState(() => _isChangingPassword = true);
    try {
      final userEmail = _user!.email;
      final credential = EmailAuthProvider.credential(
        email: userEmail!,
        password: _currentPasswordController.text,
      );
      await _user!.reauthenticateWithCredential(credential);
      await _user!.updatePassword(_newPasswordController.text);
      setState(() {
        _errorMessage = AppLocalizations.translate('passwordUpdated', context) ?? 'Password updated successfully.';
        _currentPasswordController.clear();
        _newPasswordController.clear();
      });
    } catch (e) {
      setState(() => _errorMessage = 'Failed to change password: $e');
    } finally {
      setState(() => _isChangingPassword = false);
    }
  }

  Future<void> _signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      setState(() => _errorMessage = 'Failed to sign out: $e');
    }
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, // Prevent resizing when keyboard appears
      body: _errorMessage.isNotEmpty
          ? Center(child: Text(_errorMessage))
          : _user == null
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView( // Wrap content in SingleChildScrollView
                  padding: const EdgeInsets.all(16.0),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.translate('profile', context)!,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 20),
                        ListTile(
                          leading: const Icon(Icons.email, color: Colors.blue),
                          title: Text(_user!.email ?? AppLocalizations.translate('noEmail', context) ?? 'No email'),
                          subtitle: Text(AppLocalizations.translate('email', context)!),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          AppLocalizations.translate('changePassword', context)!,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        TextField(
                          controller: _currentPasswordController,
                          decoration: InputDecoration(labelText: AppLocalizations.translate('currentPassword', context)!),
                          obscureText: true,
                        ),
                        TextField(
                          controller: _newPasswordController,
                          decoration: InputDecoration(labelText: AppLocalizations.translate('newPassword', context)!),
                          obscureText: true,
                        ),
                        const SizedBox(height: 10),
                        Center(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                            onPressed: _isChangingPassword ? null : _changePassword,
                            child: _isChangingPassword
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(color: Colors.white),
                                  )
                                : Text(AppLocalizations.translate('change', context)!, style: const TextStyle(color: Colors.white)),
                          ),
                        ),
                        const SizedBox(height: 20), // Add spacing before logout button
                        Center(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                            onPressed: _signOut,
                            child: Text(AppLocalizations.translate('logOut', context)!, style: const TextStyle(color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}