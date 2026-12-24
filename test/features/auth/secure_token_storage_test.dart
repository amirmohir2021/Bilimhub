import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumio/features/auth/data/secure_token_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final values = <String, String>{};

  setUp(() {
    values.clear();

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          switch (call.method) {
            case 'write':
              final args = Map<String, dynamic>.from(call.arguments as Map);
              values[args['key'] as String] = args['value'] as String;
              return null;

            case 'read':
              final args = Map<String, dynamic>.from(call.arguments as Map);
              return values[args['key'] as String];

            case 'delete':
              final args = Map<String, dynamic>.from(call.arguments as Map);
              values.remove(args['key'] as String);
              return null;

            default:
              return null;
          }
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('Access va refresh tokenlarni saqlash', () async {
    final storage = SecureTokenStorage();

    await storage.saveTokens(
      accessToken: 'access123',
      refreshToken: 'refresh456',
    );

    expect(await storage.getAccessToken(), 'access123');
    expect(await storage.getRefreshToken(), 'refresh456');
  });

  test('Access token mavjudligini tekshirish', () async {
    final storage = SecureTokenStorage();

    expect(await storage.hasAccessToken(), false);

    await storage.saveTokens(accessToken: 'access123');

    expect(await storage.hasAccessToken(), true);
  });

  test('Tokenlarni tozalash', () async {
    final storage = SecureTokenStorage();

    await storage.saveTokens(
      accessToken: 'access123',
      refreshToken: 'refresh456',
    );

    await storage.clearTokens();

    expect(await storage.getAccessToken(), isNull);
    expect(await storage.getRefreshToken(), isNull);
    expect(await storage.hasAccessToken(), false);
  });

  test('Bo‘sh access token saqlanmasligi kerak', () async {
    final storage = SecureTokenStorage();

    expect(() => storage.saveTokens(accessToken: '  '), throwsArgumentError);
  });
}
