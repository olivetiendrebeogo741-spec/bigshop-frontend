import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService;
  String? _token;
  String? _username;

  AuthProvider(this._apiService);

  bool get isAuthenticated => _token != null;
  String? get token => _token;
  String? get username => _username;

  Future<void> login(String username, String password) async {
    final result = await _apiService.login(username, password);
    _token = result['token'] as String;
    _username = (result['admin'] as Map<String, dynamic>?)?['username'] as String?;
    notifyListeners();
  }

  void logout() {
    _token = null;
    _username = null;
    notifyListeners();
  }
}
