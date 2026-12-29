import 'package:flutter/foundation.dart'; // gives kIsWeb
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/auth_widgets.dart'; // shared styled widgets

class ForgotPasswordPage extends StatefulWidget {
    const ForgotPasswordPage({super.key});

    @override
    State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
    final _emailController = TextEditingController(); // typed email
    bool _isLoading = false; // waiting for Supabase

    // Shows a message at the bottom of the screen.
    void _show(String message) =>
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

    Future<void> _sendLink() async {
        setState(() => _isLoading = true); // start spinner
        try {
            await Supabase.instance.client.auth.resetPasswordForEmail(
                _emailController.text.trim(), // who gets the email
                redirectTo: kIsWeb ? Uri.base.origin : null, // link returns to this app
            );
            if (!mounted) return; // page was closed
            _show('If that email has an account, a reset link was sent.');
        } on AuthException catch (e) {
            if (mounted) _show(e.message); // e.g. too many emails
        } finally {
            if (mounted) setState(() => _isLoading = false); // stop spinner
        }
    }

    @override
    void dispose() {
        _emailController.dispose(); // frees memory
        super.dispose();
    }

    @override
    Widget build(BuildContext context) {
        return AuthLayout(
            title: 'Reset password',
            children: [
                AuthField(
                    label: 'Email',
                    hint: 'you@example.com',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16), // gap
                AuthButton(
                    text: _isLoading ? 'Sending...' : 'Send reset link',
                    loading: _isLoading,
                    onPressed: _sendLink,
                ),
                const SizedBox(height: 8),
                AuthLink(text: 'Back to log in', onPressed: () => Navigator.pop(context)), // goes back
            ],
        );
    }
}