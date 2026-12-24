import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lumio/app/bilimhub_app.dart';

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

  testWidgets('Lumio bosh sahifasi ochiladi', (WidgetTester tester) async {
    await tester.pumpWidget(const LumioApp());

    // SharedPreferences ma'lumotlari yuklanishini kutamiz.
    await tester.pumpAndSettle();

    expect(find.text('Lumio'), findsOneWidget);
    expect(find.text('Bosh sahifa'), findsOneWidget);
    expect(find.text('Kashfiyot'), findsOneWidget);
    expect(find.text('Hamjamiyat'), findsOneWidget);
  });
}
