import '../../core/api/api_exception.dart';
import '../../core/storage/secure_store.dart';
import 'auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this._store, {this.delay = const Duration(seconds: 1)});

  final SecureStore _store;
  final Duration delay;

  @override
  Future<void> signIn(String email, String password) async {
    await Future<void>.delayed(delay);
    if (password.length < 8) throw const UnauthorizedException();
    await _store.writeToken('fake-${DateTime.now().millisecondsSinceEpoch}');
  }

  @override
  Future<void> signOut() => _store.deleteToken();

  @override
  Future<bool> isSignedIn() async => await _store.readToken() != null;
}
