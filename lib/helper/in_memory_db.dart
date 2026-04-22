// In-memory database for web platform (where SQLite is not supported)
import '../models/user_model.dart';

class InMemoryDatabaseHelper {
  static List<UserModel> _users = [];

  static Future<UserModel> createUser(UserModel user) async {
    user.id = _users.length + 1;
    _users.add(user);
    return user;
  }

  static Future<List<UserModel>> getAllUsers() async {
    return List.from(_users)..sort((a, b) => (a.id ?? 0).compareTo(b.id ?? 0));
  }

  static Future<UserModel?> getUserById(int id) async {
    try {
      return _users.firstWhere((u) => u.id! == id);
    } catch (e) {
      return null;
    }
  }

  static Future<int> updateUser(UserModel user) async {
    final index = _users.indexWhere((u) => u.id! == user.id!);
    if (index != -1) {
      _users[index] = user;
      return 1;
    }
    return 0;
  }

  static Future<int> deleteUser(int id) async {
    final index = _users.indexWhere((u) => u.id! == id);
    if (index != -1) {
      _users.removeAt(index);
      return 1;
    }
    return 0;
  }
}
