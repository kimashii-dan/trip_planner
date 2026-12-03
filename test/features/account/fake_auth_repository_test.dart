import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/core/api/api_exception.dart';
import 'package:trip_planner/features/account/fake_auth_repository.dart';

import '../../core/storage/fake_secure_store.dart';

void main() {
  test('a password shorter than 8 characters is rejected', () async {
    final store = FakeSecureStore();
    final repository = FakeAuthRepository(store, delay: Duration.zero);
    await expectLater(
      repository.signIn('a@b.kz', 'short'),
      throwsA(isA<UnauthorizedException>()),
    );
    expect(await repository.isSignedIn(), isFalse);
  });

  test('sign in stores a token and sign out deletes it', () async {
    final store = FakeSecureStore();
    final repository = FakeAuthRepository(store, delay: Duration.zero);
    await repository.signIn('a@b.kz', 'password1');
    expect(await repository.isSignedIn(), isTrue);
    await repository.signOut();
    expect(store.token, isNull);
  });
}
