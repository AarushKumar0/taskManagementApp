import 'package:hive/hive.dart';
import '../models/user.dart';
import '../utils/hash.dart';

class AuthService {
  static const userBoxName = 'usersBox';
  static const sessionBoxName = 'sessionBox';

  late Box<User> _userBox;
  late Box<String> _sessionBox;

  Future<void> init() async {
    _userBox = await Hive.openBox<User>(userBoxName);
    _sessionBox = await Hive.openBox<String>(sessionBoxName);
  }

  Future<bool> signup(String username, String password) async {
    if (_userBox.values.any((u) => u.username == username)) {
      return false; // user exists
    }
    final user = User(
      username: username,
      passwordHash: hashPassword(password),
    );
    await _userBox.put(username, user);
    await _sessionBox.put('currentUser', username);
    return true;
  }

  Future<bool> login(String username, String password) async {
    final user = _userBox.get(username);
    if (user == null) return false;
    if (user.passwordHash == hashPassword(password)) {
      await _sessionBox.put('currentUser', username);
      return true;
    }
    return false;
  }

  String? getCurrentUser() {
    return _sessionBox.get('currentUser');
  }

  Future<void> logout() async {
    await _sessionBox.delete('currentUser');
  }
}

