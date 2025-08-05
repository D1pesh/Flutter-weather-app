import 'package:flutter/material.dart';
import 'dart:io';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/image_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final ImageService _imageService = ImageService();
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
    // Initialize with current user if available
    _user = _authService.currentUser;
    if (_user != null) {
      _loadUserData();
    }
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
        // Update the user directly since the stream might not have fired yet
        _user = _authService.currentUser;
        await _loadUserData();
        _setLoading(false);
        notifyListeners(); // Notify listeners about the auth state change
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
    print('AuthProvider: Starting signup for $email');
    _setLoading(true);
    try {
      final success = await _authService.signUpWithEmailAndPassword(email, password, displayName);
      print('AuthProvider: Signup result: $success');
      if (success) {
        // Update the user directly since the stream might not have fired yet
        _user = _authService.currentUser;
        print('AuthProvider: User set to: ${_user?.displayName}');
        await _loadUserData();
        _setLoading(false);
        notifyListeners(); // Notify listeners about the auth state change
        return true;
      } else {
        print('AuthProvider: Signup failed');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      print('AuthProvider: Signup error: $e');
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

  Future<void> updateProfilePicture(BuildContext context) async {
    try {
      final File? imageFile = await _imageService.showImagePickerDialog(context);
      
      if (imageFile != null && _userData != null) {
        // For now, we'll store the file path as the photo URL
        // In a real app, you'd upload this to a server and get a URL back
        final updatedUser = _userData!.copyWith(
          photoURL: imageFile.path,
        );
        
        await updateUserData(updatedUser);
        
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile picture updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('Error updating profile picture: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update profile picture: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
} 