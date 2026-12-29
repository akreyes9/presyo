import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_page.dart';

// Temporary page for testing that users stay logged in.
class HomePage extends StatelessWidget {
    const HomePage({super.key});

    Future<void> _logout(BuildContext context) async {
        await Supabase.instance.client.auth.signOut(); // removes the saved session
        if (!context.mounted) return; // page was closed
        Navigator.pushAndRemoveUntil( // go to login and clear older pages
            context,
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
        );
    }

    @override
    Widget build(BuildContext context) {
        final user = Supabase.instance.client.auth.currentUser; // who is logged in
        final name = user?.userMetadata?['username'] ?? user?.email ?? ''; // name, else email

        return Scaffold(
            appBar: AppBar(title: const Text('PRESYO')), // top bar
            body: Center(
                child: Column(
                    mainAxisSize: MainAxisSize.min, // only as tall as needed
                    children: [
                        Text('Logged in as $name'),
                        const SizedBox(height: 16), // gap
                        ElevatedButton(
                            onPressed: () => _logout(context),
                            child: const Text('Log out'),
                        ),
                    ],
                ),
            ),
        );
    }
}