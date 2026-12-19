import '../model/dto/UserFriendDTO.dart';
import '../repo/UserRepository.dart';
import '../util/SharedPrefUtils.dart';
import 'ApiClient.dart';
import 'Model/ResponseEntity.dart';

class HttpRequestUser {
  static const String _url = "/users";

  static Future<ResponseEntity> login(String username, String password) =>
      ApiClient.post(
          "$_url/login", {"username": username, "password": password});

  static Future<List<UserFriendDTO>> getRecommendUserList() =>
      _getList("$_url/recommend/user/${SharedPrefUtils.getUserId()}");

  static Future<List<UserFriendDTO>> getRandomRecommendUserList() =>
      _getList("$_url/recommend/random/user/${SharedPrefUtils.getUserId()}");

  static Future<List<UserFriendDTO>> getFollowingUserList() =>
      _getList("$_url/following/${SharedPrefUtils.getUserId()}");

  static Future<List<UserFriendDTO>> getFollowerUserList() =>
      _getList("$_url/follower/${SharedPrefUtils.getUserId()}");

  static Future<int> getUserBookCount() async {
    final response = await ApiClient.get(
        "$_url/count/book?userId=${SharedPrefUtils.getUserId()}");
    return response.data;
  }

  static Future<bool> removeFollower(int followerId) async {
    final response = await ApiClient.delete(
        "$_url/${SharedPrefUtils.getUserId()}/follower/$followerId");
    return response.success;
  }

  static Future<bool> followUser(int userFriendId) async {
    final response = await ApiClient.post(
        "$_url/${SharedPrefUtils.getUserId()}/follow/$userFriendId");
    return response.success;
  }

  static Future<bool> unfollowUser(int userFriendId) async {
    final response = await ApiClient.delete(
        "$_url/${SharedPrefUtils.getUserId()}/following/$userFriendId");
    return response.success;
  }

  static Future<List<UserFriendDTO>> _getList(String path) async {
    final response = await ApiClient.get(path);
    return response.success
        ? UserRepository.parseUserFriendDTOList(response.data)
        : [];
  }
}
