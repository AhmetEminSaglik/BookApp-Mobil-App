import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_book_app/httprequest/ApiClient.dart';
import 'package:flutter_book_app/main.dart';
import 'package:flutter_book_app/product/ContactDialog.dart';
import 'package:flutter_book_app/product/RatingDialog.dart';
import 'package:flutter_book_app/util/SharedPrefUtils.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'session_test.dart' show tokenExpiringIn;

http.Response ok(Object? data) =>
    http.Response(json.encode({'success': true, 'message': '', 'data': data}), 200);

Future<void> logIn(WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Login'));
  await tester.tap(find.text('Login'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await SharedPrefUtils.initiliazeSharedPref();
    await SharedPrefUtils.clearSession();
  });

  testWidgets('Login screen is shown on startup', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('How to Login?'), findsOneWidget);
  });

  testWidgets('Failed logins say what went wrong', (tester) async {
    ApiClient.client = MockClient((_) async => http.Response('{}', 400));
    await logIn(tester);
    expect(find.text('Wrong username or password.'), findsOneWidget);

    ApiClient.client =
        MockClient((_) async => throw const SocketException('offline'));
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text(ApiClient.connectionMessage), findsOneWidget);
  });

  testWidgets('A failed page can be retried, and 401 returns to login',
      (tester) async {
    var booksStatus = 500;
    ApiClient.client = MockClient((request) async {
      if (request.url.path == '/users/login') {
        return ok({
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
        });
      }
      expect(request.headers['Authorization'], startsWith('Bearer '));
      return booksStatus == 200 ? ok([]) : http.Response('', booksStatus);
    });

    await logIn(tester);
    expect(find.text('My Books'), findsWidgets);
    expect(find.text(ApiClient.serverErrorMessage), findsOneWidget);
    // The back button has no login screen to return to.
    expect(ApiClient.navigatorKey.currentState!.canPop(), isFalse);

    booksStatus = 200;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Try again'), findsNothing);

    booksStatus = 401;
    await tester.tap(find.text('Recommends'));
    await tester.pumpAndSettle();
    expect(find.text('Login'), findsOneWidget);
    expect(find.text(ApiClient.sessionExpiredMessage), findsOneWidget);
    expect(SharedPrefUtils.hasValidSession(), isFalse);
  });

  test('The contact mail carries the subject and the message', () {
    final uri = contactMailUri('Giriş sorunu', 'Merhaba & kolay gelsin\n+1');
    expect(uri.scheme, 'mailto');
    expect(uri.path, developerEmail);
    expect(uri.query, isNot(contains('+')));
    expect(uri.queryParameters['subject'], 'BookApp Mobil - Giriş sorunu');
    expect(uri.queryParameters['body'], 'Merhaba & kolay gelsin\n+1');
  });

  testWidgets('The rating is the star the user taps', (tester) async {
    int? rating;
    await tester.pumpWidget(MaterialApp(
        home: Builder(
            builder: (context) => TextButton(
                onPressed: () async =>
                    rating = await showRatingDialog(context),
                child: const Text('open')))));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Book')); // disabled without a star
    await tester.pumpAndSettle();
    expect(find.text('Rate this book'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.star).at(3), warnIfMissed: false);
    await tester.pump();
    await tester.tap(find.text('Add Book'));
    await tester.pumpAndSettle();
    expect(rating, 4);
  });
}
