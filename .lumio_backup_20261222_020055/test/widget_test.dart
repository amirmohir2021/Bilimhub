
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bilimhub/app/bilimhub_app.dart';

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

  testWidgets('BilimHub bosh sahifasi ochiladi', (WidgetTester tester) async {
    await tester.pumpWidget(const BilimHubApp());

    // SharedPreferences ma'lumotlari yuklanishini kutamiz.
    await tester.pumpAndSettle();

    expect(find.text('BilimHub'), findsOneWidget);
    expect(find.text('Bosh sahifa'), findsOneWidget);
    expect(find.text('Kashfiyot'), findsOneWidget);
    expect(find.text('Hamjamiyat'), findsOneWidget);
  });
}
