import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:hiddify/zephyr/core/format.dart';

void main() {
  setUpAll(() async {
    Intl.defaultLocale = 'fr';
    await initializeDateFormatting('fr');
  });
  group('formatBytes', () {
    test('moins de 1 Go en Mo sans décimale', () {
      expect(formatBytes(640 * 1024 * 1024), '640 Mo');
      expect(formatBytes(0), '0 Mo');
      expect(formatBytes(1024 * 1024 * 1024 - 1), '1024 Mo');
    });

    test('à partir de 1 Go avec une décimale et une virgule', () {
      expect(formatBytes(1024 * 1024 * 1024), '1,0 Go');
      expect(formatBytes(2355 * 1024 * 1024), '2,3 Go');
      expect(formatBytes(10 * 1024 * 1024 * 1024), '10,0 Go');
    });
  });

  group('formatRemaining', () {
    test('sans date -> Illimité', () {
      expect(formatRemaining(null), 'Illimité');
    });

    test('expiré -> Expiré', () {
      expect(formatRemaining(DateTime.now().subtract(const Duration(seconds: 1))), 'Expiré');
    });

    test('24 h ou plus -> "X j Y h"', () {
      final future = DateTime.now().add(const Duration(days: 29, hours: 22));
      final result = formatRemaining(future);
      expect(result, startsWith('29 j'));
      expect(result, contains('h'));
    });

    test('moins de 24 h -> HH:MM:SS', () {
      final future = DateTime.now().add(const Duration(hours: 3, minutes: 30, seconds: 45));
      final result = formatRemaining(future);
      expect(result, matches(r'\d{2}:\d{2}:\d{2}'));
    });
  });

  group('formatExpiry', () {
    test('sans date -> Illimité', () {
      expect(formatExpiry(null), 'Illimité');
    });

    test('avec date -> "Expire le dd MMM yyyy" en fr', () {
      Intl.defaultLocale = 'fr';
      final date = DateTime(2027, 1, 19);
      final result = formatExpiry(date);
      expect(result, startsWith('Expire le 19 janv. 2027'));
    });
  });
}
