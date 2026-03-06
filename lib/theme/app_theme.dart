import 'package:flutter/material.dart';

class AppTheme {
    static const Color black = Color(0xFF1A1A1A);
    static const Color grey = Color(0xFF2D2D2D);
    static const Color gold = Color(0xFFD4AF37);
    static const Color white = Colors.white;

    static final ThemeData darkTheme = ThemeData(
        brightness: Brightness.dark,
        primaryColor: gold,
        scaffoldBackgroundColor: black,
        colorScheme: const ColorScheme.dark(
            primary: gold,
            secondary: gold,
            surface: grey,
        ),
        // Estilo para los inputs de texto
        inputDecorationTheme: InputDecorationTheme(
            labelStyle: const TextStyle(color: white),
            enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: white.withOpacity(0.5)),
            ),
            focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: gold),
            ),
            prefixIconColor: gold,
        ),
    );
}