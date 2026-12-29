import 'package:flutter/material.dart'; // Flutter's UI widgets

const kBlue = Color(0xFF1B639D); // titles and links
const kAmber = Color(0xFFFFB627); // main button
const kBackground = Color(0xFFDAE9F8); // light blue page color
const kFieldFill = Color(0xFFF5F9FE); // inside of text boxes
const kBorder = Color(0xFF9BB0C9); // text box outline
const kText = Color(0xFF14233B); // dark text

// The layout both pages share: background, logo, title, white card.
class AuthLayout extends StatelessWidget {
    final String title; // heading above the card
    final List<Widget> children; // what goes inside the card

    const AuthLayout({super.key, required this.title, required this.children});

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            backgroundColor: kBackground, // page color
            body: SafeArea( // avoids the notch and status bar
                child: SingleChildScrollView( // scrolls when the keyboard opens
                    padding: const EdgeInsets.fromLTRB(20, 80, 20, 24), // left, top, right, bottom
                    child: Center( // centers horizontally
                        child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 360), // limits width on big screens
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch, // full width children
                                children: [
                                    Image.asset('assets/images/presyo_logo.png', height: 48), // PRESYO logo
                                    const SizedBox(height: 16), // gap
                                    const Text(
                                        'Know every price in your store.', // tagline
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 14, color: kText),
                                    ),
                                    const SizedBox(height: 24), // gap
                                    Text(
                                        title, // "Log in" or "Create account"
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kBlue),
                                    ),
                                    const SizedBox(height: 16), // gap
                                    Container( // the white card
                                        padding: const EdgeInsets.all(18), // space inside
                                        decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(18), // rounded corners
                                            boxShadow: const [
                                                BoxShadow(color: Color(0x141B639D), blurRadius: 18, offset: Offset(0, 6)), // soft shadow
                                            ],
                                        ),
                                        child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.stretch,
                                            children: children, // fields and buttons
                                        ),
                                    ),
                                ],
                            ),
                        ),
                    ),
                ),
            ),
        );
    }
}

// A text box with its label above it.
class AuthField extends StatelessWidget {
    final String label; // text above the box
    final String hint; // grey placeholder
    final TextEditingController controller; // holds the typed text
    final bool obscure; // hides the text if true
    final TextInputType? keyboardType; // which keyboard to show
    final Widget? suffix; // optional icon on the right

    const AuthField({
        super.key,
        required this.label,
        required this.hint,
        required this.controller,
        this.obscure = false,
        this.keyboardType,
        this.suffix,
    });

    // Builds a rounded outline in the given color.
    OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: color),
    );

    @override
    Widget build(BuildContext context) {
        return Column(
            crossAxisAlignment: CrossAxisAlignment.start, // label on the left
            children: [
                Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: kText)),
                const SizedBox(height: 6), // gap
                TextField(
                    controller: controller,
                    obscureText: obscure,
                    keyboardType: keyboardType,
                    decoration: InputDecoration(
                        hintText: hint,
                        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                        filled: true, // turns on the fill color
                        fillColor: kFieldFill,
                        suffixIcon: suffix,
                        contentPadding: const EdgeInsets.all(12),
                        enabledBorder: _border(kBorder), // normal outline
                        focusedBorder: _border(kBlue), // outline while typing
                    ),
                ),
            ],
        );
    }
}

// The big amber button.
class AuthButton extends StatelessWidget {
    final String text; // button label
    final VoidCallback? onPressed; // null disables the button

    const AuthButton({super.key, required this.text, required this.onPressed});

    @override
    Widget build(BuildContext context) {
        return SizedBox(
            height: 46,
            child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                    backgroundColor: kAmber,
                    foregroundColor: kText, // label color
                    elevation: 0, // no shadow
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
        );
    }
}

// A small underlined link.
class AuthLink extends StatelessWidget {
    final String text; // link label
    final VoidCallback onPressed; // what happens on tap

    const AuthLink({super.key, required this.text, required this.onPressed});

    @override
    Widget build(BuildContext context) {
        return TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(
                foregroundColor: kBlue,
                padding: const EdgeInsets.symmetric(horizontal: 4), // tight sides
            ),
            child: Text(
                text,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
        );
    }
}