import 'dart:convert';

import 'package:flutter_book_app/model/User.dart';
import 'package:flutter_book_app/util/HttpUtil.dart';
import 'package:flutter_book_app/util/SharedPrefUtils.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

String tokenExpiringIn(Duration duration) {
  final exp = DateTime.now().add(duration).millisecondsSinceEpoch ~/ 1000;
  final payload = base64Url.encode(utf8.encode(json.encode({'exp': exp})));
  return 'header.${payload.replaceAll('=', '')}.signature';
}

void main() {
  test('session is stored without the password and sent as a bearer token',
      () async {
    SharedPreferences.setMockInitialValues({'password': 'old'});
    FlutterSecureStorage.setMockInitialValues({});
    // What the server returns: there is no password field.
    final user = User.fromJson({
      'id': 7,
      'name': 'James',
      'lastname': 'Charles',
      'username': 'user3',
      'gender': 'man',
      'followers': 1,
      'following': 2,
      'imgUrl': '',
    });
    final token = tokenExpiringIn(const Duration(days: 30));

    await SharedPrefUtils.setLoginDataUser(user, token);

    expect(SharedPrefUtils.sp.containsKey('password'), isFalse);
    // The token is only in the encrypted storage.
    expect(SharedPrefUtils.sp.containsKey('token'), isFalse);
    expect(await const FlutterSecureStorage().read(key: 'token'), token);
    expect(SharedPrefUtils.getUser().username, 'user3');
    expect(HttpUtil.getHeaders()['Authorization'], 'Bearer $token');
    expect(HttpUtil.getHeaders().containsKey('X-API-KEY'), isFalse);
    expect(SharedPrefUtils.hasValidSession(), isTrue);

    await SharedPrefUtils.setLoginDataUser(
        user, tokenExpiringIn(const Duration(hours: -1)));
    expect(SharedPrefUtils.hasValidSession(), isFalse);

    await SharedPrefUtils.clearSession();
    expect(await const FlutterSecureStorage().read(key: 'token'), isNull);
    expect(SharedPrefUtils.hasValidSession(), isFalse);
  });
}
