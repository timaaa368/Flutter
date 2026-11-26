import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this._secureStore);

  final SecureStore _secureStore;

  bool signedIn = false;
  bool loading = false;

  Future<void> loadToken() async {
    final token = await _secureStore.readToken();

    signedIn = token != null && token.isNotEmpty;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    if (password.length < 8) {
      return false;
    }

    loading = true;
    notifyListeners();

    try {
      await Future<void>.delayed(const Duration(seconds: 1));

      final token = 'tok_${email.hashCode}';

      await _secureStore.saveToken(token);

      signedIn = true;
      return true;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _secureStore.deleteToken();

    signedIn = false;
    notifyListeners();
  }
}
