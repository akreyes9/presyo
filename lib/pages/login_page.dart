import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/auth_widgets.dart'; // shared styled widgets
import 'signup_page.dart';

class LoginPage extends StatefulWidget {
    const LoginPage({super.key});

    @override
    State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
    final _emailController = TextEditingController();
    final _passwordController = TextEditingController();

    bool _isLoading = false;
    bool _obscurePassword = true;

    Future<void> _login() async {
        setState(() => _isLoading = true);

        try {
            await Supabase.instance.client.auth.signInWithPassword(
                email: _emailController.text.trim(),
                password: _passwordController.text,
            );

            if (!mounted) return;

            // Show a small message at the bottom of the screen.
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Login successful!')),
            );
        } on AuthException catch (e) {
            // Supabase says no (weak password, email already used, etc.).
            // "e.message" is the explanation it gives us.
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(e.message)),
            );
        } finally {
            if (mounted) setState(() => _isLoading = false);
        }
    }

    // dispose() runs when the page is closed. We clean up the controllers
    // here so they do not keep using memory.
    @override
    void dispose() {
        _emailController.dispose();
        _passwordController.dispose();
        super.dispose();
    }

    // build() draws the screen. It runs again every time setState is called.
    @override
    Widget build(BuildContext context) {
        return AuthLayout( // shared background, logo and card
            title: 'Log in',
            children: [
                AuthField(
                    label: 'Email',
                    hint: 'you@example.com',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress, // shows the @ key
                ),
                const SizedBox(height: 16), // gap
                AuthField(
                    label: 'Password',
                    hint: 'Your password',
                    controller: _passwordController,
                    obscure: _obscurePassword,
                    suffix: IconButton( // show/hide password
                        icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword), // flips true/false
                    ),
                ),
                Align( // pushes the link to the right
                    alignment: Alignment.centerRight,
                    child: AuthLink(
                        text: 'Forgot password?',
                        onPressed: () => ScaffoldMessenger.of(context).showSnackBar( // placeholder for now
                            const SnackBar(content: Text('Password reset is coming soon.')),
                        ),
                    ),
                ),
                const SizedBox(height: 8),
                AuthButton(
                    text: _isLoading ? 'Loading...' : 'Log in',
                    onPressed: _isLoading ? null : _login, // disabled while loading
                ),
                const SizedBox(height: 8),
                Wrap( // question and link, wraps on small screens
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                        const Text("New here?", style: TextStyle(fontSize: 12, color: Colors.blueGrey)),
                        AuthLink(
                            text: 'Create an account',
                            onPressed: () => Navigator.pushReplacement( // swaps to the other page
                                context,
                                MaterialPageRoute(builder: (context) => const SignUpPage()),
                            ),
                        ),
                    ],
                ),
            ],
        );
    }
}