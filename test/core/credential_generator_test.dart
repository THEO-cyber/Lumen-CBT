import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/core/security/credential_generator.dart';

void main() {
  group('CredentialGenerator', () {
    final generator = CredentialGenerator(random: Random(42));
    const ambiguous = {'0', 'O', '1', 'I'};

    test('exam number has the SCHOOL-CLASS-CODE shape', () {
      final examNumber =
          generator.generateExamNumber(className: 'Form 4 Arts');
      expect(examNumber, matches(RegExp(r'^[A-Z0-9]+-[A-Z0-9]+-[A-Z0-9]{4}$')));
    });

    test('derives a short class code from a free-text class name', () {
      expect(generator.classCodeFrom('Form 4 Arts'), 'FORM');
      expect(generator.classCodeFrom('F4A'), 'F4A');
      expect(generator.classCodeFrom(''), 'GEN');
    });

    test('the random code segment excludes ambiguous characters', () {
      for (var i = 0; i < 200; i++) {
        final examNumber =
            generator.generateExamNumber(className: 'Lower Sixth');
        final code = examNumber.split('-').last;
        for (final char in code.split('')) {
          expect(ambiguous.contains(char), isFalse,
              reason: 'code "$code" contains ambiguous character "$char"');
        }
      }
    });
  });
}
