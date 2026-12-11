import 'dart:math';

/// Generates readable login credentials: a student exam number of the
/// form `{SCHOOL}-{CLASS}-{CODE}` (FR-AUTH-04) and a temporary staff
/// password, with characters that are easy to confuse on a printed slip
/// (0/O, 1/I/l) excluded from the alphanumeric portion.
class CredentialGenerator {
  CredentialGenerator({Random? random}) : _random = random ?? Random.secure();

  final Random _random;

  /// Letters and digits only, with 0/O and 1/I/l removed.
  static const _safeAlphabet = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';

  /// Derives a short, uppercase class code from a free-text class name,
  /// e.g. "Form 4 Arts" -> "F4A", "Lower Sixth Science" -> "LSSC".
  String classCodeFrom(String className) {
    final cleaned =
        className.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
    if (cleaned.isEmpty) return 'GEN';
    return cleaned.length <= 4 ? cleaned : cleaned.substring(0, 4);
  }

  /// A 4-character random code drawn from [_safeAlphabet].
  String _randomCode([int length = 4]) {
    final buffer = StringBuffer();
    for (var i = 0; i < length; i++) {
      buffer.write(_safeAlphabet[_random.nextInt(_safeAlphabet.length)]);
    }
    return buffer.toString();
  }

  /// Builds a candidate exam number. Callers that need uniqueness must
  /// retry with a fresh call if the repository reports a collision.
  String generateExamNumber({
    required String className,
    String schoolPrefix = 'LMN',
  }) {
    final prefix = schoolPrefix.toUpperCase();
    final classCode = classCodeFrom(className);
    return '$prefix-$classCode-${_randomCode()}';
  }

  /// A one-time temporary password for a new teacher account (FR-AUTH-09),
  /// built to always satisfy [PasswordPolicy] (at least one letter and
  /// one digit) rather than leaving that to chance.
  String generateTemporaryPassword({int length = 10}) {
    const letters = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    const digits = '23456789';
    final chars = <String>[
      letters[_random.nextInt(letters.length)],
      digits[_random.nextInt(digits.length)],
    ];
    for (var i = chars.length; i < length; i++) {
      chars.add(_safeAlphabet[_random.nextInt(_safeAlphabet.length)]);
    }
    chars.shuffle(_random);
    return chars.join();
  }
}
