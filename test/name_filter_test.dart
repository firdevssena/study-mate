import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/social/domain/name_filter.dart';

void main() {
  test('ordinary names and room names pass', () {
    for (final s in [
      'Firdevs', 'Beyza', 'Ayşe Nur', 'Epic Coder', 'Computation 101',
      'Amina', 'Dickens', 'Nigeria trip', 'Grapes', 'Sınav haftası', '📚 Okuma',
    ]) {
      expect(NameFilter.allowed(s), isTrue, reason: s);
    }
  });

  test('obscenities and disguised spellings are caught', () {
    for (final s in ['siktir', 'S1KT1R git', 'o.r.o.s.p.u', 'FUUUCK', 'b1tch', 'Orospu çocuğu', 'şerefsiz']) {
      expect(NameFilter.allowed(s), isFalse, reason: s);
    }
  });
}
