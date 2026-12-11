import 'package:aegis/core/utils/number_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatMoney', () {
    test('groups thousands and keeps two decimals by default', () {
      expect(formatMoney(1129.53), '\$1,129.53');
      expect(formatMoney(8), '\$8.00');
    });

    test('supports whole-dollar formatting', () {
      expect(formatMoney(203938, decimals: 0), '\$203,938');
    });
  });
}
