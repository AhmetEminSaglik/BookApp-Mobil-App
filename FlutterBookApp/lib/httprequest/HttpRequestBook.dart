import '../model/Book.dart';
import '../repo/BookRepository.dart';
import '../util/SharedPrefUtils.dart';
import 'ApiClient.dart';

class HttpRequestBook {
  static const String _url = "/books";

  static Future<List<Book>> getRecommendedBookListByPoint() =>
      _getList("$_url/recommend/point");

  static Future<List<Book>> getRecommendedBookListByTotalRead() =>
      _getList("$_url/recommend/totalread");

  static Future<List<Book>> getRecommendedBookListByFriendRead() =>
      _getList("$_url/recommend/friend/${SharedPrefUtils.getUserId()}");

  static Future<List<Book>> getReadBookList() =>
      _getList("$_url/readby/${SharedPrefUtils.getUserId()}");

  static Future<void> setUserReadBookConnection(
      int userId, int bookId, int rate) async {
    await ApiClient.post("$_url/$bookId/readby/user/$userId/rate/$rate");
  }

  static Future<void> destroyUserReadBookConnection(
      int userId, int bookId) async {
    await ApiClient.delete("$_url/$bookId/readby/user/$userId");
  }

  static Future<bool> isBookReadByUser(int bookId) async {
    final response =
        await ApiClient.get("$_url/${SharedPrefUtils.getUserId()}/$bookId");
    return response.data != null;
  }

  static Future<List<Book>> _getList(String path) async {
    final response = await ApiClient.get(path);
    return response.success ? BookRepository.parseBookList(response.data) : [];
  }
}
