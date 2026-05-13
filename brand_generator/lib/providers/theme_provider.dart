import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/brand_identity.dart';

class ThemeProvider extends ChangeNotifier {
  // Start with a default theme so the app looks good on launch
  BrandIdentity _identity = BrandIdentity(
    primaryColor: '6200EE',
    secondaryColor: '03DAC6',
    backgroundColor: 'FFFFFF',
    fontFamily: 'Montserrat',
    borderRadius: 12.0,
    tagline: 'Your Awesome Brand',
  );

  BrandIdentity get identity => _identity;

  ThemeData get themeData {
    final Color primary = _hexToColor(_identity.primaryColor);
    final Color secondary = _hexToColor(_identity.secondaryColor);
    final Color background = _hexToColor(_identity.backgroundColor);
    
    final bool isDark = background.computeLuminance() < 0.5;

    // Safely load the font. If the AI hallucinates a non-existent font, fallback to Roboto.
    TextTheme textTheme;
    try {
      textTheme = GoogleFonts.getTextTheme(_identity.fontFamily).apply(
        bodyColor: isDark ? Colors.white : Colors.black, 
        displayColor: isDark ? Colors.white : Colors.black
      );
    } catch (e) {
      textTheme = GoogleFonts.robotoTextTheme().apply(
        bodyColor: isDark ? Colors.white : Colors.black, 
        displayColor: isDark ? Colors.white : Colors.black
      );
    }

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: primary,
        secondary: secondary,
        surface: background,
      ),
      textTheme: textTheme,
      scaffoldBackgroundColor: background,
      // Apply the generated border radius globally to elements like Buttons and Fields
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: primary.computeLuminance() > 0.5 ? Colors.black : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_identity.borderRadius),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_identity.borderRadius),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: primary, width: 2),
          borderRadius: BorderRadius.circular(_identity.borderRadius),
        ),
      ),
    );
  }

  // Call this when Gemini returns a new identity
  void updateIdentity(BrandIdentity newIdentity) {
    _identity = newIdentity;
    notifyListeners(); // This is the magic that rebuilds the UI
  }

  // Helper to convert hex strings like "#FF5733" or "FF5733" to Flutter Colors
  Color _hexToColor(String hexString) {
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    try {
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (e) {
      return Colors.blue; // Fallback color if the AI gives a bad hex code
    }
  }
}
