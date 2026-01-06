import 'package:flutter/material.dart';
import 'package:dating_app/data/models/users/user_model.dart';
import 'package:dating_app/data/repositories/user_repository.dart';

class UserProvider with ChangeNotifier {
  final UserRepository _userRepository = UserRepository();
  
  User? _currentUser;
  List<Map<String, dynamic>> _matches = [];
  bool _isLoading = false;
  String? _error;

  User? get currentUser => _currentUser;
  List<Map<String, dynamic>> get matches => _matches;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void logout() {
    _currentUser = null;
    _matches = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  // Mock login/init for now since we don't have full auth flow
  Future<void> initializeUser(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentUser = await _userRepository.getUser(userId);
      await fetchMatches(userId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> registerUser(User user, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentUser = await _userRepository.createUser(user, password);
      // After registration, maybe fetch matches?
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMatches(String userId) async {
    try {
      _matches = await _userRepository.getMatches(userId);
      notifyListeners();
    } catch (e) {
      print('Error fetching matches: $e');
      // Don't necessarily block UI for this, just empty matches
    }
  }
}
