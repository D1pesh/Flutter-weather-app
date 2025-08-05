import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';

class ThemeProvider extends ChangeNotifier {
  final AuthProvider _authProvider;
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  ThemeProvider(this._authProvider) {
    _loadThemePreference();
    // Listen to auth provider changes to update theme when user data changes
    _authProvider.addListener(_onAuthChanged);
  }

  void _onAuthChanged() {
    if (_authProvider.userData != null) {
      final newDarkMode = _authProvider.userData!.isDarkMode;
      if (newDarkMode != _isDarkMode) {
        print('ThemeProvider: Auth changed, updating theme from $_isDarkMode to $newDarkMode');
        _isDarkMode = newDarkMode;
        notifyListeners();
      }
    }
  }

  void _loadThemePreference() {
    if (_authProvider.userData != null) {
      _isDarkMode = _authProvider.userData!.isDarkMode;
      print('ThemeProvider: Loaded theme preference - isDarkMode: $_isDarkMode');
      notifyListeners();
    }
  }

  Future<void> toggleTheme() async {
    print('ThemeProvider: Toggling theme from $_isDarkMode to ${!_isDarkMode}');
    _isDarkMode = !_isDarkMode;
    notifyListeners();

    if (_authProvider.userData != null) {
      final updatedUser = _authProvider.userData!.copyWith(
        isDarkMode: _isDarkMode,
      );
      await _authProvider.updateUserData(updatedUser);
      print('ThemeProvider: Updated user data with isDarkMode: $_isDarkMode');
    } else {
      print('ThemeProvider: No user data available to update');
    }
  }

  ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      cardTheme: CardThemeData(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.dark,
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      cardTheme: CardThemeData(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  ThemeData get currentTheme => _isDarkMode ? darkTheme : lightTheme;

  @override
  void dispose() {
    _authProvider.removeListener(_onAuthChanged);
    super.dispose();
  }
} 