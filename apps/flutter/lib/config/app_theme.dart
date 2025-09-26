import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTheme {
  // Color palette matching the web portal
  static const Color _primaryBlue = Color(0xFF4F9CF9);
  static const Color _primaryBlueHover = Color(0xFF3182F6);
  static const Color _successGreen = Color(0xFF2EA043);
  static const Color _warningOrange = Color(0xFFFB8500);
  static const Color _errorRed = Color(0xFFF85149);
  
  // Dark theme colors (primary)
  static const Color _darkBackground = Color(0xFF0B0F14);
  static const Color _darkSurface = Color(0xFF111823);
  static const Color _darkCardBg = Color(0xFF111823);
  static const Color _darkInputBg = Color(0xFF0E141C);
  static const Color _darkBorder = Color(0xFF1F2730);
  static const Color _darkText = Color(0xFFE6EDF3);
  static const Color _darkMutedText = Color(0xFF9FB1C1);
  
  // Light theme colors
  static const Color _lightBackground = Color(0xFFFAFBFC);
  static const Color _lightSurface = Color(0xFFFFFFFF);
  static const Color _lightCardBg = Color(0xFFFFFFFF);
  static const Color _lightInputBg = Color(0xFFF6F8FA);
  static const Color _lightBorder = Color(0xFFD1D9E0);
  static const Color _lightText = Color(0xFF24292F);
  static const Color _lightMutedText = Color(0xFF656D76);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      
      // Color scheme
      colorScheme: const ColorScheme.light(
        primary: _primaryBlue,
        primaryContainer: Color(0xFFE3F2FD),
        secondary: _successGreen,
        secondaryContainer: Color(0xFFE8F5E8),
        surface: _lightSurface,
        background: _lightBackground,
        error: _errorRed,
        errorContainer: Color(0xFFFFEBEE),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: _lightText,
        onBackground: _lightText,
        onError: Colors.white,
        outline: _lightBorder,
      ),
      
      // Typography
      textTheme: _buildTextTheme(_lightText, _lightMutedText),
      
      // App bar
      appBarTheme: AppBarTheme(
        backgroundColor: _lightSurface,
        foregroundColor: _lightText,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: TextStyle(
          color: _lightText,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          fontFamily: 'Inter',
        ),
      ),
      
      // Scaffold
      scaffoldBackgroundColor: _lightBackground,
      
      // Card theme
      cardTheme: CardTheme(
        color: _lightCardBg,
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: _lightBorder, width: 1),
        ),
      ),
      
      // Input decoration
      inputDecorationTheme: _buildInputDecorationTheme(
        _lightInputBg,
        _lightBorder,
        _lightText,
        _lightMutedText,
      ),
      
      // Button themes
      elevatedButtonTheme: _buildElevatedButtonTheme(_primaryBlue, Colors.white),
      outlinedButtonTheme: _buildOutlinedButtonTheme(_lightBorder, _lightText),
      textButtonTheme: _buildTextButtonTheme(_primaryBlue),
      
      // Other themes
      bottomNavigationBarTheme: _buildBottomNavTheme(
        _lightSurface,
        _lightText,
        _lightMutedText,
      ),
      
      dialogTheme: DialogTheme(
        backgroundColor: _lightSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: _lightSurface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
      ),
      
      dividerTheme: DividerThemeData(color: _lightBorder),
      
      iconTheme: IconThemeData(color: _lightMutedText),
      
      switchTheme: _buildSwitchTheme(_primaryBlue),
      
      checkboxTheme: _buildCheckboxTheme(_primaryBlue),
      
      radioTheme: _buildRadioTheme(_primaryBlue),
      
      sliderTheme: _buildSliderTheme(_primaryBlue),
      
      progressIndicatorTheme: ProgressIndicatorThemeData(color: _primaryBlue),
      
      snackBarTheme: SnackBarThemeData(
        backgroundColor: _darkCardBg,
        contentTextStyle: const TextStyle(color: _darkText),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      
      // Color scheme
      colorScheme: const ColorScheme.dark(
        primary: _primaryBlue,
        primaryContainer: Color(0xFF1E3A5F),
        secondary: _successGreen,
        secondaryContainer: Color(0xFF1B3B1B),
        surface: _darkSurface,
        background: _darkBackground,
        error: _errorRed,
        errorContainer: Color(0xFF5D1A1A),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: _darkText,
        onBackground: _darkText,
        onError: Colors.white,
        outline: _darkBorder,
      ),
      
      // Typography
      textTheme: _buildTextTheme(_darkText, _darkMutedText),
      
      // App bar
      appBarTheme: AppBarTheme(
        backgroundColor: _darkSurface,
        foregroundColor: _darkText,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: TextStyle(
          color: _darkText,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          fontFamily: 'Inter',
        ),
      ),
      
      // Scaffold
      scaffoldBackgroundColor: _darkBackground,
      
      // Card theme
      cardTheme: CardTheme(
        color: _darkCardBg,
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: _darkBorder, width: 1),
        ),
      ),
      
      // Input decoration
      inputDecorationTheme: _buildInputDecorationTheme(
        _darkInputBg,
        _darkBorder,
        _darkText,
        _darkMutedText,
      ),
      
      // Button themes
      elevatedButtonTheme: _buildElevatedButtonTheme(_primaryBlue, Colors.white),
      outlinedButtonTheme: _buildOutlinedButtonTheme(_darkBorder, _darkText),
      textButtonTheme: _buildTextButtonTheme(_primaryBlue),
      
      // Other themes
      bottomNavigationBarTheme: _buildBottomNavTheme(
        _darkSurface,
        _darkText,
        _darkMutedText,
      ),
      
      dialogTheme: DialogTheme(
        backgroundColor: _darkSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: _darkSurface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
      ),
      
      dividerTheme: DividerThemeData(color: _darkBorder),
      
      iconTheme: IconThemeData(color: _darkMutedText),
      
      switchTheme: _buildSwitchTheme(_primaryBlue),
      
      checkboxTheme: _buildCheckboxTheme(_primaryBlue),
      
      radioTheme: _buildRadioTheme(_primaryBlue),
      
      sliderTheme: _buildSliderTheme(_primaryBlue),
      
      progressIndicatorTheme: ProgressIndicatorThemeData(color: _primaryBlue),
      
      snackBarTheme: SnackBarThemeData(
        backgroundColor: _lightCardBg,
        contentTextStyle: const TextStyle(color: _lightText),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
  
  // Helper methods
  static TextTheme _buildTextTheme(Color primaryColor, Color secondaryColor) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: primaryColor,
        fontFamily: 'Inter',
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: primaryColor,
        fontFamily: 'Inter',
      ),
      displaySmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: primaryColor,
        fontFamily: 'Inter',
      ),
      headlineMedium: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: primaryColor,
        fontFamily: 'Inter',
      ),
      headlineSmall: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: primaryColor,
        fontFamily: 'Inter',
      ),
      titleLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: primaryColor,
        fontFamily: 'Inter',
      ),
      titleMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: primaryColor,
        fontFamily: 'Inter',
      ),
      titleSmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: secondaryColor,
        fontFamily: 'Inter',
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.normal,
        color: primaryColor,
        fontFamily: 'Inter',
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: primaryColor,
        fontFamily: 'Inter',
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.normal,
        color: secondaryColor,
        fontFamily: 'Inter',
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: primaryColor,
        fontFamily: 'Inter',
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: secondaryColor,
        fontFamily: 'Inter',
      ),
      labelSmall: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: secondaryColor,
        fontFamily: 'Inter',
      ),
    );
  }
  
  static InputDecorationTheme _buildInputDecorationTheme(
    Color fillColor,
    Color borderColor,
    Color textColor,
    Color labelColor,
  ) {
    return InputDecorationTheme(
      filled: true,
      fillColor: fillColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: _primaryBlue, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: _errorRed),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: _errorRed, width: 2),
      ),
      labelStyle: TextStyle(color: labelColor, fontFamily: 'Inter'),
      hintStyle: TextStyle(color: labelColor, fontFamily: 'Inter'),
      helperStyle: TextStyle(color: labelColor, fontFamily: 'Inter'),
      errorStyle: const TextStyle(color: _errorRed, fontFamily: 'Inter'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }
  
  static ElevatedButtonThemeData _buildElevatedButtonTheme(
    Color backgroundColor,
    Color foregroundColor,
  ) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.2),
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          fontFamily: 'Inter',
        ),
      ),
    );
  }
  
  static OutlinedButtonThemeData _buildOutlinedButtonTheme(
    Color borderColor,
    Color foregroundColor,
  ) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: foregroundColor,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide(color: borderColor),
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          fontFamily: 'Inter',
        ),
      ),
    );
  }
  
  static TextButtonThemeData _buildTextButtonTheme(Color foregroundColor) {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: foregroundColor,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          fontFamily: 'Inter',
        ),
      ),
    );
  }
  
  static BottomNavigationBarThemeData _buildBottomNavTheme(
    Color backgroundColor,
    Color selectedColor,
    Color unselectedColor,
  ) {
    return BottomNavigationBarThemeData(
      backgroundColor: backgroundColor,
      selectedItemColor: _primaryBlue,
      unselectedItemColor: unselectedColor,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
      selectedLabelStyle: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        fontFamily: 'Inter',
      ),
      unselectedLabelStyle: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.normal,
        fontFamily: 'Inter',
      ),
    );
  }
  
  static SwitchThemeData _buildSwitchTheme(Color activeColor) {
    return SwitchThemeData(
      thumbColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return Colors.white;
        }
        return Colors.grey[300];
      }),
      trackColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return activeColor;
        }
        return Colors.grey;
      }),
    );
  }
  
  static CheckboxThemeData _buildCheckboxTheme(Color activeColor) {
    return CheckboxThemeData(
      fillColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return activeColor;
        }
        return Colors.transparent;
      }),
      checkColor: MaterialStateProperty.all(Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    );
  }
  
  static RadioThemeData _buildRadioTheme(Color activeColor) {
    return RadioThemeData(
      fillColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return activeColor;
        }
        return Colors.grey;
      }),
    );
  }
  
  static SliderThemeData _buildSliderTheme(Color activeColor) {
    return SliderThemeData(
      activeTrackColor: activeColor,
      inactiveTrackColor: activeColor.withOpacity(0.3),
      thumbColor: activeColor,
      overlayColor: activeColor.withOpacity(0.2),
      valueIndicatorColor: activeColor,
      valueIndicatorTextStyle: const TextStyle(
        color: Colors.white,
        fontFamily: 'Inter',
      ),
    );
  }
}

// Custom colors for specific use cases
class AppColors {
  static const Color primary = _primaryBlue;
  static const Color primaryHover = _primaryBlueHover;
  static const Color success = _successGreen;
  static const Color warning = _warningOrange;
  static const Color error = _errorRed;
  
  // Status colors
  static const Color wipingActive = Color(0xFFFF6B35);
  static const Color wipingPending = Color(0xFFFFA726);
  static const Color wipingComplete = _successGreen;
  static const Color wipingFailed = _errorRed;
  
  // Device status colors
  static const Color deviceConnected = _successGreen;
  static const Color deviceDisconnected = Color(0xFF757575);
  static const Color deviceError = _errorRed;
  static const Color deviceUnknown = _warningOrange;
  
  // Compliance colors
  static const Color nistCompliant = _successGreen;
  static const Color dodCompliant = Color(0xFF2196F3);
  static const Color blockchainVerified = Color(0xFF9C27B0);
  
  // Additional semantic colors
  static const Color info = Color(0xFF29B6F6);
  static const Color secure = Color(0xFF66BB6A);
  static const Color encrypted = Color(0xFFAB47BC);
}