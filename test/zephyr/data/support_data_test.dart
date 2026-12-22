import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/zephyr/data/support_data.dart';

void main() {
  test('cinq guides, aucun vide', () {
    expect(guides, hasLength(5));
    expect(guides.every((g) => g.steps.isNotEmpty), isTrue);
  });

  test('textes du diagnostic', () {
    expect(speedVerdict(8), 'bon');
    expect(speedVerdict(2), startsWith('moyen'));
    expect(speedVerdict(.5), startsWith('faible'));
    expect(latencyAdvice(80), isNull);
    expect(latencyAdvice(400), isNotNull);
  });
}
