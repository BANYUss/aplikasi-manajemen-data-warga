import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:manajemen_data_warga/core/utils/formatters.dart';
import 'package:manajemen_data_warga/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Menampilkan halaman Login saat belum ada token tersimpan',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(ManajemenDataWargaApp(prefs: prefs));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke Sistem'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
    expect(find.text('Petugas'), findsOneWidget);
    expect(find.text('URL Server'), findsOneWidget);
  });

  test('Validator Nomor KK, email, dan kode pos bekerja sesuai aturan', () {
    expect(AppValidators.exact16Digits('', 'Nomor KK'), isNotNull);
    expect(AppValidators.exact16Digits('31750001', 'Nomor KK'), isNotNull);
    expect(
      AppValidators.exact16Digits('317500000000000A', 'Nomor KK'),
      isNotNull,
    );
    expect(
      AppValidators.exact16Digits('3175000000000001', 'Nomor KK'),
      isNull,
    );

    expect(AppValidators.email(''), isNotNull);
    expect(AppValidators.email('invalid-email'), isNotNull);
    expect(AppValidators.email('admin@efea'), isNotNull);
    expect(AppValidators.email('admin@efea.test'), isNull);

    expect(AppValidators.optionalPostalCode(''), isNull);
    expect(AppValidators.optionalPostalCode('13110'), isNull);
    expect(AppValidators.optionalPostalCode('1311A'), isNotNull);
  });
}
