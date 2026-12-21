import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_book_app/core/i18n/tr.dart';
import 'package:flutter_book_app/cubit/login/LoginCubit.dart';
import 'package:flutter_book_app/enum/EnumRecommendBy.dart';
import 'package:flutter_book_app/httprequest/ApiClient.dart';
import 'package:flutter_book_app/main.dart';
import 'package:flutter_book_app/util/SharedPrefUtils.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'session_test.dart' show tokenExpiringIn;

Future<void> pickLanguage(WidgetTester tester, String from, String to) async {
  await tester.ensureVisible(find.textContaining(from));
  await tester.tap(find.textContaining(from));
  await tester.pumpAndSettle();
  await tester.tap(find.text(to));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await SharedPrefUtils.initiliazeSharedPref();
    await SharedPrefUtils.clearSession();
    appLanguage.value = 'en';
  });
  tearDown(() => appLanguage.value = null);

  test('tr fills in the values and falls back to English', () {
    expect(tr('Author: {0}', ['Ada']), 'Author: Ada');
    appLanguage.value = 'tr';
    expect(tr('Author: {0}', ['Ada']), 'Yazar: Ada');
    expect(tr('Unknown text'), 'Unknown text');
  });

  test('Every text of the app has a Turkish translation', () {
    appLanguage.value = 'tr';
    final keys = {
      LoginCubit.wrongCredentialsMessage,
      ApiClient.connectionMessage,
      ApiClient.sessionExpiredMessage,
      ApiClient.forbiddenMessage,
      ApiClient.serverErrorMessage,
      ApiClient.failedMessage,
      for (final by in EnumRecommendBy.values) by.name,
    };
    final call = RegExp(r'\btr\(\s*"([^"]*)"');
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      if (file.path.endsWith('tr.dart')) continue;
      for (final match in call.allMatches(file.readAsStringSync())) {
        keys.add(match[1]!.replaceAll(r'\n', '\n'));
      }
    }
    expect(keys.length, greaterThan(40));
    expect(keys.where((key) => tr(key) == key), isEmpty);
  });

  testWidgets('The login screen changes language and keeps what was typed',
      (tester) async {
    ApiClient.client = MockClient((_) async => http.Response('{}', 400));
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'user1');
    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Wrong username or password.'), findsOneWidget);

    await pickLanguage(tester, 'English', 'Türkçe');

    expect(find.text('Giriş'), findsOneWidget);
    expect(find.text('Kullanıcı adı veya şifre yanlış.'), findsOneWidget);
    expect(find.text('user1'), findsOneWidget);
  });

  testWidgets('The home screen changes language and logout keeps the choice',
      (tester) async {
    ApiClient.client = MockClient((request) async {
      final data = request.url.path == '/users/login'
          ? {
              'token': tokenExpiringIn(const Duration(days: 30)),
              'user': {
                'id': 7,
                'name': 'James',
                'lastname': 'Charles',
                'username': 'user3',
                'gender': 'man',
                'followers': 1,
                'following': 2,
                'imgUrl': '',
              },
            }
          : [];
      return http.Response(
          json.encode({'success': true, 'message': '', 'data': data}), 200);
    });
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recommends'));
    await tester.pumpAndSettle();

    await pickLanguage(tester, 'English', 'Türkçe');
    // Still on the same tab, in Turkish.
    expect(find.text('Öneriler'), findsNWidgets(2));
    expect(find.text('Kitap'), findsOneWidget);

    await tester.tap(find.text('Çıkış'));
    await tester.pumpAndSettle();
    expect(find.text('Giriş'), findsOneWidget);
    appLanguage.value = null;
    await loadAppLanguage();
    expect(appLanguage.value, 'tr');
  });
}
