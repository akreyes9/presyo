import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'pages/reset_password_page.dart';

final navigatorKey = GlobalKey<NavigatorState>(); // lets us navigate without a context

// Opens the new password screen when the user arrives from the reset link.
void listenForRecovery() {
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
        if (data.event != AuthChangeEvent.passwordRecovery) return; // ignore other events
        WidgetsBinding.instance.addPostFrameCallback((_) { // wait until the app is drawn
            navigatorKey.currentState?.push(
                MaterialPageRoute(builder: (context) => const ResetPasswordPage()),
            );
        });
        WidgetsBinding.instance.ensureVisualUpdate(); // makes sure a frame happens
    });
}