import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_cache.dart';

class UserRepository {
  UserRepository(this._api, this._cache);

  final ApiClient _api;
  final UsersCache _cache;

  Future<({List<User> items, bool fromCache})> getAll() async {
    try {
      final data = await _api.get(Uri.https(_api.host, '/users'));

      final users = (data as List<dynamic>)
          .map((item) => User.fromJson(item as Map<String, dynamic>))
          .toList();

      await _cache.save(users);

      return (items: users, fromCache: false);
    } on NoConnectionException {
      final cachedUsers = await _cache.load();

      if (cachedUsers == null) {
        rethrow;
      }

      return (items: cachedUsers, fromCache: true);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw BadResponseException('users: $e');
    }
  }

  Future<User> getById(int id) async {
    try {
      final data = await _api.get(Uri.https(_api.host, '/users/$id'));

      return User.fromJson(data as Map<String, dynamic>);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw BadResponseException('users/$id: $e');
    }
  }

  Future<User> create(User draft) async {
    try {
      final uri = Uri.https(_api.host, '/users');
      final data = await _api.post(uri, draft.toJson());

      return User.fromJson(data as Map<String, dynamic>);
    } on ApiException {
      rethrow;
    } on FormatException catch (e) {
      throw BadResponseException(e.message);
    } catch (e) {
      throw BadResponseException('POST users: $e');
    }
  }
}
