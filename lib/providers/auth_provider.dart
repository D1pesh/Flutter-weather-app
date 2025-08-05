import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  UserModel? _user;
  UserModel? _userData;
  bool _isLoading = false;

  UserModel? get user => _user;
  UserModel? get userData => _userData;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _init();
  }

  void _init() {
    _authService.authStateChanges.listen((UserModel? user) {
      _user = user;
      if (user != null) {
        _loadUserData();
      } else {
        _userData = null;
      }
      notifyListeners();
    });
  }

  Future<void> _loadUserData() async {
    if (_user != null) {
      _userData = await _authService.getUserData(_user!.uid);
      notifyListeners();
    }
  }

  Future<bool> signInWithEmailAndPassword(String email, String password) async {
    _setLoading(true);
    try {
      final success = await _authService.signInWithEmailAndPassword(email, password);
      if (success) {
        await _loadUserData();
        _setLoading(false);
        return true;
      } else {
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setLoading(false);
      return false;
    }
  }

  Future<bool> signUpWithEmailAndPassword(String email, String password, String displayName) async {
    _setLoading(true);
    try {
      final success = await _authService.signUpWithEmailAndPassword(email, password, displayName);
      if (success) {
        await _loadUserData();
        _setLoading(false);
        return true;
      } else {
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setLoading(false);
      return false;
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _authService.signOut();
      _user = null;
      _userData = null;
    } catch (e) {
      print('Error signing out: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateUserData(UserModel userData) async {
    try {
      await _authService.updateUserData(userData);
      _userData = userData;
      notifyListeners();
    } catch (e) {
      print('Error updating user data: $e');
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
} 