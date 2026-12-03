import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../core/errors/app_failure.dart';
import '../auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repository;
  StreamSubscription<User?>? _sub;

  User? _user;
  bool _isBusy = false;
  String? _errorMessage;

  AuthViewModel({required AuthRepository repository})
    : _repository = repository {
    _user = _repository.currentUser;
    _sub = _repository.authStateChanges().listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  User? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  Future<bool> signIn(String email, String password) async {
    return _runAuthAction(() => _repository.signIn(email, password));
  }

  Future<bool> signUp(String email, String password) async {
    return _runAuthAction(() => _repository.signUp(email, password));
  }

  Future<void> signOut() async {
    _errorMessage = null;
    await _repository.signOut();
    notifyListeners();
  }

  Future<bool> _runAuthAction(Future<dynamic> Function() action) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await action();
      _isBusy = false;
      notifyListeners();
      return true;
    } on AppFailure catch (e) {
      _errorMessage = e.userMessage;
      _isBusy = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Não foi possível concluir a autenticação.';
      _isBusy = false;
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
