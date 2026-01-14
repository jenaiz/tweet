import 'package:flutter/material.dart';

class AppTheme {
  // Light Theme
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.light(
      primary: const Color(0xFF1DA1F2),
      secondary: const Color(0xFF14171A),
      surface: Colors.white,
      background: Colors.white,
      error: Colors.red,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: const Color(0xFF14171A),
      onBackground: const Color(0xFF14171A),
      onError: Colors.white,
    ),
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Color(0xFF14171A),
      elevation: 0,
      centerTitle: false,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: const Color(0xFF1DA1F2),
      unselectedItemColor: const Color(0xFF657786),
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFFE1E8ED),
      thickness: 1,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Color(0xFF14171A)),
      bodyMedium: TextStyle(color: Color(0xFF14171A)),
      bodySmall: TextStyle(color: Color(0xFF657786)),
    ),
    iconTheme: const IconThemeData(color: Color(0xFF657786)),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF5F8FA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: BorderSide.none,
      ),
      hintStyle: const TextStyle(color: Color(0xFF657786)),
    ),
    tabBarTheme: const TabBarThemeData(
      labelColor: Color(0xFF14171A),
      unselectedLabelColor: Color(0xFF657786),
      indicatorColor: Color(0xFF1DA1F2),
      indicatorSize: TabBarIndicatorSize.tab,
    ),
  );

  // Dark Theme
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.dark(
      primary: const Color(0xFF1DA1F2),
      secondary: const Color(0xFF8899A6),
      surface: const Color(0xFF15202B),
      background: const Color(0xFF000000),
      error: Colors.red,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Colors.white,
      onBackground: Colors.white,
      onError: Colors.white,
    ),
    scaffoldBackgroundColor: const Color(0xFF000000),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF000000),
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: const Color(0xFF000000),
      selectedItemColor: const Color(0xFF1DA1F2),
      unselectedItemColor: const Color(0xFF8899A6),
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    cardTheme: const CardThemeData(
      color: Color(0xFF15202B),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFF38444D),
      thickness: 1,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.white),
      bodyMedium: TextStyle(color: Colors.white),
      bodySmall: TextStyle(color: Color(0xFF8899A6)),
    ),
    iconTheme: const IconThemeData(color: Color(0xFF8899A6)),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF15202B),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: BorderSide.none,
      ),
      hintStyle: const TextStyle(color: Color(0xFF8899A6)),
    ),
    tabBarTheme: const TabBarThemeData(
      labelColor: Colors.white,
      unselectedLabelColor: Color(0xFF8899A6),
      indicatorColor: Color(0xFF1DA1F2),
      indicatorSize: TabBarIndicatorSize.tab,
    ),
  );
}
