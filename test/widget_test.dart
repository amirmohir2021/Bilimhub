import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lumio/app/lumio_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'name': 'Azizbek',
      'surname': 'Karimov',
      'interestCategories': ['Dasturlash va IT'],
      'interestTopics': ['Python', 'Flutter'],
      'customInterest': '',
      'interestDiscoveryChoice': '',
    });
  });

  testWidgets('Lumio demo rejimidan bosh sahifaga o‘tadi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LumioApp());
    await tester.pumpAndSettle();

    // Dastlab demo sahifasi ochilishi kerak.
    expect(find.text('Lumio'), findsOneWidget);
    expect(find.text('Demo rejimida davom etish'), findsOneWidget);

    // Demo rejimiga kiramiz.
    await tester.tap(find.text('Demo rejimida davom etish'));
    await tester.pumpAndSettle();

    // Asosiy sahifa va navigatsiya tekshiriladi.
    expect(find.text('Bosh sahifa'), findsOneWidget);
    expect(find.text('Kashfiyot'), findsOneWidget);
    expect(find.text('Hamjamiyat'), findsOneWidget);
  });
}
