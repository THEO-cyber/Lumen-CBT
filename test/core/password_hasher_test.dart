import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/core/security/password_hasher.dart';

void main() {
  group('PasswordHasher', () {
    // Low cost parameters so the suite stays fast; production uses the
    // OWASP-recommended defaults (see the class's default constructor).
    final hasher = PasswordHasher(memoryKib: 512, iterations: 1);

    test('hash then verify succeeds for the correct password', () async {
      final encoded = await hasher.hash('Correct Horse 123!');
      expect(await hasher.verify('Correct Horse 123!', encoded), isTrue);
    });

    test('verify fails for a wrong password', () async {
      final encoded = await hasher.hash('Correct Horse 123!');
      expect(await hasher.verify('wrong password', encoded), isFalse);
    });

    test('never stores the plain text in the encoded hash', () async {
      const plain = 'super-secret-value';
      final encoded = await hasher.hash(plain);
      expect(encoded.contains(plain), isFalse);
    });

    test('two hashes of the same password differ (random salt)', () async {
      final a = await hasher.hash('same-password');
      final b = await hasher.hash('same-password');
      expect(a, isNot(equals(b)));
    });

    test('rejects a malformed encoded hash instead of throwing', () async {
      expect(await hasher.verify('anything', 'not-a-valid-hash'), isFalse);
    });

    test('6-digit PIN hashing round-trips like a password', () async {
      final encoded = await hasher.hash('481290');
      expect(await hasher.verify('481290', encoded), isTrue);
      expect(await hasher.verify('000000', encoded), isFalse);
    });
  });
}
