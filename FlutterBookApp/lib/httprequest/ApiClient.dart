import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_book_app/core/i18n/tr.dart';
import 'package:http/http.dart' as http;

import '../pages/LoginScreen.dart';
import '../util/CustomSnackBar.dart';
import '../util/HttpUtil.dart';
import '../util/SharedPrefUtils.dart';
import 'BaseHttpRequest.dart';
import 'Model/ResponseEntity.dart';

/// A failed request. [message] is English; pass it to [tr] to show it.
class ApiException implements Exception {
  final int? statusCode;
  final String message;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Sends every backend request and turns failures into an [ApiException].
class ApiClient {
  static const connectionMessage =
      "Could not reach the server. Check your connection and try again.";
  static const sessionExpiredMessage =
      "Your session has expired. Please log in again.";
  static const forbiddenMessage = "You are not allowed to do this.";
  static const serverErrorMessage = "Server error. Please try again later.";
  static const failedMessage = "The request failed. Please try again.";

  static const _timeout = Duration(seconds: 15);
  static final navigatorKey = GlobalKey<NavigatorState>();
  static final messengerKey = GlobalKey<ScaffoldMessengerState>();

  /// Tests replace this with a fake.
  static http.Client client = http.Client();

  static Future<ResponseEntity> get(String path) => _send("GET", path);

  static Future<ResponseEntity> post(String path, [Object? body]) =>
      _send("POST", path, body);

  static Future<ResponseEntity> delete(String path) => _send("DELETE", path);

  static Future<ResponseEntity> _send(String method, String path,
      [Object? body]) async {
    final request = http.Request(
        method, Uri.parse("${BaseHttpRequestConfig.baseUrl}$path"));
    request.headers.addAll(HttpUtil.getHeaders());
    if (body != null) request.body = json.encode(body);

    final http.Response response;
    try {
      response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(_timeout);
    } catch (e) {
      // No internet, DNS failure, closed connection or timeout.
      throw const ApiException(connectionMessage);
    }

    final code = response.statusCode;
    if (code == 401) await _endSession();
    if (code < 200 || code >= 300) {
      throw ApiException(_messageFor(code), statusCode: code);
    }
    try {
      return ResponseEntity.fromJson(
          json.decode(utf8.decode(response.bodyBytes)));
    } catch (e) {
      // For example an HTML page from a proxy.
      throw ApiException(serverErrorMessage, statusCode: code);
    }
  }

  static String _messageFor(int code) {
    if (code == 401) return sessionExpiredMessage;
    if (code == 403) return forbiddenMessage;
    if (code >= 500) return serverErrorMessage;
    return failedMessage;
  }

  static Future<void> _endSession() async {
    // When several requests get 401 together, only the first one logs out.
    if (SharedPrefUtils.getToken().isEmpty) return;
    await logout();
    showMessage(sessionExpiredMessage);
  }

  static Future<void> logout() async {
    await SharedPrefUtils.clearSession();
    navigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false);
  }

  static void showMessage(String message) {
    messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(CustomSnackBar.getSnackBar(tr(message)));
  }

  /// Runs an action the user started and shows a message when it fails.
  static Future<bool> tryAction(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } on ApiException catch (e) {
      // The session message is already shown on the login screen.
      if (e.statusCode != 401) showMessage(e.message);
      return false;
    }
  }
}
