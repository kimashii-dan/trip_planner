import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'auth_repository.dart';

class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._repository);

  final AuthRepository _repository;

  bool loading = false;
  ApiException? error;

  Future<bool> signIn(String email, String password) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await _repository.signIn(email, password);
    } on ApiException catch (e) {
      error = e;
    }
    loading = false;
    notifyListeners();
    return error == null;
  }

  Future<void> signOut() => _repository.signOut();
}
