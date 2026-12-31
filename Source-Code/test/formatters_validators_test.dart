import 'package:flutter_test/flutter_test.dart';

import 'package:donora/core/formatters.dart';
import 'package:donora/core/validators.dart';

void main() {
  group('DonoraFormatters', () {
    test('formats currency with separators and symbols', () {
      expect(DonoraFormatters.currency(12500, currencyCode: 'USD'), '\$12,500');
      expect(DonoraFormatters.currency(450.5, currencyCode: 'INR'), '₹450.50');
      expect(DonoraFormatters.compactCurrency(15400, currencyCode: 'USD'), '\$15.4k');
      expect(DonoraFormatters.compactCurrency(2000000, currencyCode: 'EUR'), '€2M');
    });

    test('computes initials and percentages', () {
      expect(DonoraFormatters.initials('Ananya Sharma'), 'AS');
      expect(DonoraFormatters.initials('Donora'), 'D');
      expect(DonoraFormatters.percent(0.746), '75%');
    });
  });

  group('DonoraValidators', () {
    test('validates positive amounts', () {
      expect(DonoraValidators.positiveAmount(''), isNotNull);
      expect(DonoraValidators.positiveAmount('-10'), isNotNull);
      expect(DonoraValidators.positiveAmount('0'), isNotNull);
      expect(DonoraValidators.positiveAmount('250.50'), isNull);
    });

    test('validates emails and phone numbers', () {
      expect(DonoraValidators.email('invalid-email', required: true), isNotNull);
      expect(DonoraValidators.email('donor@donora.org', required: true), isNull);
      expect(DonoraValidators.phone('123'), isNotNull);
      expect(DonoraValidators.phone('+91 98201 44512'), isNull);
    });

    test('sanitizes text and detects spam patterns', () {
      expect(
        DonoraValidators.sanitizeText('  Hello\x00   world \n '),
        'Hello world',
      );
      expect(DonoraValidators.containsSpamContent('aaaaaa buy now'), isTrue);
      expect(
        DonoraValidators.containsSpamContent(
          'http://a.com http://b.com http://c.com',
        ),
        isTrue,
      );
      expect(
        DonoraValidators.safeText('Clean donation description', label: 'Info'),
        isNull,
      );
      expect(
        DonoraValidators.safeText('aaaaaa', label: 'Info'),
        isNotNull,
      );
    });
  });
}
