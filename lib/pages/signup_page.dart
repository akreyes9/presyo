import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/auth_widgets.dart'; // shared styled widgets
import 'login_page.dart';

// StatefulWidget = a widget that can change (like when the button says "Loading..."). 
class SignUpPage extends StatefulWidget {
    const SignUpPage({super.key});

    // This connects the page to its State class.
    @override
    State<SignUpPage> createState() => _SignUpPageState();
}

// The underscore (_) at the start means "private": only this file can use it.
class _SignUpPageState extends State<SignUpPage> {

    // Controllers are like "mailboxes" that hold what the user typed.
    final _emailController = TextEditingController();
    final _passwordController = TextEditingController();
    final _usernameController = TextEditingController();

    // true = we are waiting for Supabase to answer.
    bool _isLoading = false;

    // true = password is hidden as dots, false = password is visible. The "eye" icon will flip this.
    bool _obscurePassword = true;

    // This function runs when the user presses the Sign Up button.
    // Future<void> = "it does something slow and gives back nothing".
    Future<void> _signUp() async {
        // Stop early if the password is shorter than 8 characters.
        if (_passwordController.text.length < 8) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Password must be at least 8 characters.')),
            );
            return; // skips the Supabase call
        }

        // setState tells Flutter: "something changed, redraw the screen!"
        // Here it turns the button into "Loading...".
        setState(() => _isLoading = true);

        // try = "attempt this". If something goes wrong, jump to the catch part.
        try {
            // Send the email and password to Supabase and wait for the answer.
            await Supabase.instance.client.auth.signUp(
                email: _emailController.text.trim(), // trim() removes extra spaces
                password: _passwordController.text,
                data: {
                    'username': _usernameController.text.trim(),
                },
            );

            // After an "await", the user may have already left this page.
            // If so, stop here so the app does not crash.
            if (!mounted) return;

            // Show a small message at the bottom of the screen.
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Account created!')),
            );
        } on AuthException catch (e) {
            // Supabase said no (weak password, email already used, etc.).
            // "e.message" is the explanation it gives us.
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(e.message)),
            );
        } finally {
            // "finally" runs no matter what (success or error).
            // We always want the button to stop saying "Loading...".
            if (mounted) setState(() => _isLoading = false);
        }
    }

    // dispose() runs when the page is closed. We clean up the controllers here so they do not keep using memory.
    @override
    void dispose() {
        _emailController.dispose();
        _passwordController.dispose();
        _usernameController.dispose();
        super.dispose();
    }

    // build() draws the screen. It runs again every time setState is called.
    @override
    Widget build(BuildContext context) {
        return AuthLayout( // shared background, logo and card
            title: 'Create account',
            children: [
                AuthField(label: 'Your name', hint: 'e.g. Maria Santos', controller: _usernameController),
                const SizedBox(height: 16), // gap
                AuthField(
                    label: 'Email',
                    hint: 'you@example.com',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress, // shows the @ key
                ),
                const SizedBox(height: 16), // gap
                AuthField(
                    label: 'Password',
                    hint: 'Create a password',
                    controller: _passwordController,
                    obscure: _obscurePassword,
                    suffix: IconButton( // show/hide password
                        icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword), // flips true/false
                    ),
                ),
                const SizedBox(height: 6),
                const Text('Use at least 8 characters.', style: TextStyle(fontSize: 12, color: kBlue)), // helper text
                const SizedBox(height: 14),
                AuthButton(
                    text: _isLoading ? 'Loading...' : 'Create account',
                    onPressed: _isLoading ? null : _signUp, // disabled while loading
                ),
                const SizedBox(height: 8),
                Wrap( // question and link, wraps on small screens
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                        const Text("Already have an account?", style: TextStyle(fontSize: 12, color: Colors.blueGrey)),
                        AuthLink(
                            text: 'Log in',
                            onPressed: () => Navigator.pushReplacement( // swaps to the other page
                                context,
                                MaterialPageRoute(builder: (context) => const LoginPage()),
                            ),
                        ),
                    ],
                ),
            ],
        );
    }
}