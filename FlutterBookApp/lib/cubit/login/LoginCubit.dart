import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_book_app/httprequest/ApiClient.dart';
import 'package:flutter_book_app/httprequest/HttpRequestUser.dart';
import 'package:flutter_book_app/pages/HomeScreen.dart';
import 'package:flutter_book_app/repo/UserRepository.dart';
import 'package:flutter_book_app/util/SharedPrefUtils.dart';

import '../../enum/EnumLoginState.dart';

class LoginCubit extends Cubit<EnumLoginState> {
  LoginCubit() : super(EnumLoginState.LoginInitial);

  static const wrongCredentialsMessage = "Wrong username or password.";

  /// Why the last login failed, in English.
  String errorMessage = "";

  Future<void> login(
      BuildContext context, String username, String password) async {
    if (state == EnumLoginState.LoginLoading) return;
    emit(EnumLoginState.LoginLoading);
    try {
      final response = await HttpRequestUser.login(username, password);
      if (!response.success) {
        _fail(wrongCredentialsMessage);
        return;
      }
      await SharedPrefUtils.setLoginDataUser(
          UserRepository.parseUser(response.data['user']),
          response.data['token']);
      emit(EnumLoginState.LoginSuccess);
      if (context.mounted) _openHome(context);
    } on ApiException catch (e) {
      // The backend answers 400 to a wrong username or password.
      _fail(e.statusCode == 400 ? wrongCredentialsMessage : e.message);
    }
  }

  void _fail(String message) {
    errorMessage = message;
    emit(EnumLoginState.LoginError);
  }

  Future<void> resumeSession(BuildContext context) async {
    await SharedPrefUtils.initiliazeSharedPref();
    if (SharedPrefUtils.hasValidSession() && context.mounted) {
      _openHome(context);
    }
  }

  // Replaces the login screen, so the back button does not return to it.
  void _openHome(BuildContext context) {
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (context) => const HomeScreen()));
  }
}
