import 'SharedPrefUtils.dart';

class HttpUtil {
  static Map<String, String> getHeaders() {
    final token = SharedPrefUtils.getToken();
    return {
      'Content-Type': 'application/json; charset=UTF-8',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }
}
