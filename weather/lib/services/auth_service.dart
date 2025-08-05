import '../models/user_model.dart';

class AuthService {
  UserModel? _currentUser;
  bool _isLoading = false;

  // Get current user
  UserModel? get currentUser => _currentUser;

  // Auth state changes stream
  Stream<UserModel?> get authStateChanges {
    return Stream.value(_currentUser);
  }

  // Sign in with email and password
  Future<bool> signInWithEmailAndPassword(String email, String password) async {
    try {
      _isLoading = true;
      
      // Simulate authentication delay
      await Future.delayed(const Duration(seconds: 1));
      
      // Simple validation
      if (email.isEmpty || password.isEmpty) {
        _isLoading = false;
        return false;
      }
      
      // For demo purposes, accept any email/password
      _currentUser = UserModel(
        uid: 'user_${DateTime.now().millisecondsSinceEpoch}',
        displayName: email.split('@')[0], // Use email prefix as display name
        email: email,
        photoURL: null,
      );
      
      _isLoading = false;
      return true;
    } catch (e) {
      print('Error signing in: $e');
      _isLoading = false;
      return false;
    }
  }

  // Sign up with email and password
  Future<bool> signUpWithEmailAndPassword(String email, String password, String displayName) async {
    try {
      print('Starting signup process for: $email');
      _isLoading = true;
      
      // Simulate registration delay
      await Future.delayed(const Duration(seconds: 1));
      
      // Simple validation
      if (email.isEmpty || password.isEmpty || displayName.isEmpty) {
        print('Validation failed: email=$email, password=${password.isNotEmpty}, displayName=$displayName');
        _isLoading = false;
        return false;
      }
      
      // For demo purposes, create new user
      _currentUser = UserModel(
        uid: 'user_${DateTime.now().millisecondsSinceEpoch}',
        displayName: displayName,
        email: email,
        photoURL: null,
      );
      
      print('User created successfully: ${_currentUser?.displayName}');
      _isLoading = false;
      return true;
    } catch (e) {
      print('Error signing up: $e');
      _isLoading = false;
      return false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      _currentUser = null;
    } catch (e) {
      print('Error signing out: $e');
    }
  }

  // Get user data (simplified)
  Future<UserModel?> getUserData(String uid) async {
    return _currentUser;
  }

  // Update user data (simplified)
  Future<void> updateUserData(UserModel user) async {
    try {
      _currentUser = user;
    } catch (e) {
      print('Error updating user data: $e');
    }
  }

  bool get isLoading => _isLoading;
} 