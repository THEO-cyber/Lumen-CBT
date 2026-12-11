/// FR-AUTH-01 requires a "strong password" for the SuperAdmin account;
/// this is the one place that definition lives.
class PasswordPolicy {
  const PasswordPolicy({this.minLength = 8});

  final int minLength;

  List<String> violations(String password) {
    final issues = <String>[];
    if (password.length < minLength) {
      issues.add('At least $minLength characters');
    }
    if (!password.contains(RegExp('[A-Za-z]'))) {
      issues.add('At least one letter');
    }
    if (!password.contains(RegExp('[0-9]'))) {
      issues.add('At least one digit');
    }
    return issues;
  }

  bool isStrong(String password) => violations(password).isEmpty;
}
