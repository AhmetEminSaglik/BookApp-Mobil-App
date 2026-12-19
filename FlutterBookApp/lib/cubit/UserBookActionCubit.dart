import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_book_app/httprequest/HttpRequestBook.dart';
import 'package:flutter_book_app/util/SharedPrefUtils.dart';

class UserBookActionCubit extends Cubit<bool> {
  UserBookActionCubit(super.initialState);

  Future<void> createUserReadBookConnection(int bookId, int rate) async {
    await HttpRequestBook.setUserReadBookConnection(
        SharedPrefUtils.getUserId(), bookId, rate);
    emit(true);
  }

  Future<void> destroyUserReadBookConnection(int bookId) async {
    await HttpRequestBook.destroyUserReadBookConnection(
        SharedPrefUtils.getUserId(), bookId);
    emit(true);
  }
}
