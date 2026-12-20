import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/zephyr/features/activation/license_key_formatter.dart';

void main() {
  group('LicenseKeyFormatter.normalize', () {
    test('normalise le premier exemple avec tirets et minuscules', () {
      expect(LicenseKeyFormatter.normalize('actv-test-0001'), 'ACTV-TEST-0001');
    });

    test('normalise le deuxième exemple avec espaces et majuscules', () {
      expect(LicenseKeyFormatter.normalize('ACTV TEST 0001'), 'ACTV-TEST-0001');
    });

    test('retire les caractères après les 12 caractères alphanumériques', () {
      expect(LicenseKeyFormatter.normalize('actv test 0001 xyz'), 'ACTV-TEST-0001');
    });

    test('ne conserve que les lettres ASCII et les chiffres', () {
      expect(LicenseKeyFormatter.normalize('ab-é_12/34!cd'), 'AB12-34CD');
    });

    test('traite les limites vide, courte et trop longue', () {
      expect(LicenseKeyFormatter.normalize(''), '');
      expect(LicenseKeyFormatter.normalize('a'), 'A');
      expect(LicenseKeyFormatter.normalize('abcdefghijklmnop'), 'ABCD-EFGH-IJKL');
    });
  });

  group('LicenseKeyFormatter.isComplete', () {
    test('n’accepte qu’une clé de 12 caractères alphanumériques', () {
      expect(LicenseKeyFormatter.isComplete('ACTV-TEST-0001'), isTrue);
      expect(LicenseKeyFormatter.isComplete('ACTV-TEST-000'), isFalse);
      expect(LicenseKeyFormatter.isComplete(''), isFalse);
      expect(LicenseKeyFormatter.isComplete('ACTV-TEST-0001-XYZ'), isTrue);
    });
  });

  test('masque la clé entière dans les représentations de journal', () {
    expect(LicenseKeyFormatter.mask('ACTV-TEST-0001'), 'ACTV-****-****');
    expect(LicenseKeyFormatter.mask(''), '');
  });

  test('le curseur suit les caractères normalisés après insertion des tirets', () {
    const formatter = LicenseKeyTextInputFormatter();
    final result = formatter.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: 'actvtest0001', selection: TextSelection.collapsed(offset: 8)),
    );
    expect(result.text, 'ACTV-TEST-0001');
    expect(result.selection, const TextSelection.collapsed(offset: 9));
  });

  test('la sélection est bornée à la clé formatée', () {
    const formatter = LicenseKeyTextInputFormatter();
    final result = formatter.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: 'actvtest0001xyz', selection: TextSelection.collapsed(offset: 15)),
    );
    expect(result.text, 'ACTV-TEST-0001');
    expect(result.selection, const TextSelection.collapsed(offset: 14));
  });
}
