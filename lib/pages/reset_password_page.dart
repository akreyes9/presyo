import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/auth_widgets.dart'; // shared styled widgets
import 'login_page.dart';

class ResetPasswordPage extends StatefulWidget {
    const ResetPasswordPage({super.key});

    @override
    State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
    final _passwordController = TextEditingController(); // new password
    bool _isLoading = false;
    bool _obscure = true; // hides the password
    String? _error; // message under the field

    Future<void> _save() async {
        if (_passwordController.text.length < 8) { // same rule as signup
            setState(() => _error = 'Too short. Use at least 8 characters.');
            return;
        }
        setState(() {
            _isLoading = true;
            _error = null;
        });
        try {
            await Supabase.instance.client.auth.updateUser(
                UserAttributes(password: _passwordController.text), // saves new password
            );
            await Supabase.instance.client.auth.signOut(); // make them log in again
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Password updated. Please log in.')),
            );
            Navigator.pushAndRemoveUntil( // go to login and clear older pages
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (route) => false,
            );
        } on AuthException catch (e) {
            if (mounted) setState(() => _error = e.message); // e.g. same as old password
        } finally {
            if (mounted) setState(() => _isLoading = false);
        }
    }

    @override
    void dispose() {
        _passwordController.dispose();
        super.dispose();
    }

    @override
    Widget build(BuildContext context) {
        return AuthLayout(
            title: 'New password',
            children: [
                AuthField(
                    label: 'New password',
                    hint: 'At least 8 characters',
                    controller: _passwordController,
                    obscure: _obscure,
                    error: _error,
                    suffix: IconButton( // show/hide
                        icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20),
                        onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                ),
                const SizedBox(height: 16),
                AuthButton(
                    text: _isLoading ? 'Saving...' : 'Save password',
                    loading: _isLoading,
                    onPressed: _save,
                ),
            ],
        );
    }
}