import 'package:flutter/foundation.dart';
import '../../core/services/api_service.dart';
import '../../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService;

  AuthProvider({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  bool _isLoading = false;
  bool _isLoggedIn = false;
  bool _isGuest = false;
  User _user = User.guest();
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  bool get isGuest => _isGuest;
  User get user => _user;
  String? get userId => _user.id;
  String get fullName => _user.fullName;
  String get fullNameUr => _user.fullNameUr;
  String get email => _user.email;
  String get location => _user.location;
  String get locationUr => _user.locationUr;
  List<String> get primaryCrops => List.unmodifiable(_user.primaryCrops);
  String? get errorMessage => _errorMessage;

  Future<void> loadSession() async {
    final userMap = await _apiService.getSavedUser();
    final token = await _apiService.getToken();
    if (userMap != null && token != null && token.isNotEmpty) {
      _user = User.fromJson(userMap);
      _isLoggedIn = true;
      _isGuest = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _apiService.login(
        email: email.trim(),
        password: password,
      );
      final token = result['token'] as String? ?? '';
      final userMap = result['user'] as Map<String, dynamic>?;
      if (token.isNotEmpty && userMap != null) {
        await _apiService.saveSession(
          token: token,
          user: userMap,
          persist: rememberMe,
        );
        _user = User.fromJson(userMap);
        _isLoggedIn = true;
        _isGuest = false;
        return true;
      }
      _errorMessage = 'Invalid server response. Missing token or user.';
      return false;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Unable to sign in. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _apiService.register(
        fullName: fullName.trim(),
        email: email.trim(),
        password: password,
      );
      final token = result['token'] as String? ?? '';
      final userMap = result['user'] as Map<String, dynamic>?;
      if (token.isNotEmpty && userMap != null) {
        await _apiService.saveSession(token: token, user: userMap);
        _user = User.fromJson(userMap);
        _isLoggedIn = true;
        _isGuest = false;
        return true;
      }
      _errorMessage = 'Invalid server response. Missing token or user.';
      return false;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Unable to register. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> continueAsGuest() async {
    await _apiService.clearSession();
    _user = User.guest();
    _isLoggedIn = false;
    _isGuest = true;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> updateProfile({
    required String fullName,
    String? fullNameUr,
    required String email,
    required String location,
    String? locationUr,
    required List<String> primaryCrops,
  }) async {
    _user = _user.copyWith(
      fullName: fullName.trim().isEmpty ? _user.fullName : fullName.trim(),
      fullNameUr: fullNameUr != null ? fullNameUr.trim() : _user.fullNameUr,
      email: email.trim().isEmpty ? _user.email : email.trim(),
      location: location.trim().isEmpty ? _user.location : location.trim(),
      locationUr: locationUr != null ? locationUr.trim() : _user.locationUr,
      primaryCrops: List<String>.from(primaryCrops),
    );
    notifyListeners();

    await _apiService.saveLocalUser(_user.toJson());

    if (_isLoggedIn && _user.id != null) {
      final updated = await _apiService.updateProfile(
        userId: _user.id!,
        fullName: _user.fullName,
        fullNameUr: _user.fullNameUr,
        email: _user.email,
        location: _user.location,
        locationUr: locationUr,
        primaryCrops: _user.primaryCrops,
      );
      if (updated != null) {
        _user = User.fromJson(updated);
        await _apiService.saveLocalUser(_user.toJson());
        notifyListeners();
      }
    }
  }

  Future<void> signOut() async {
    await _apiService.clearSession();
    _user = User.guest();
    _isLoggedIn = false;
    _isGuest = false;
    _errorMessage = null;
    notifyListeners();
  }
}
