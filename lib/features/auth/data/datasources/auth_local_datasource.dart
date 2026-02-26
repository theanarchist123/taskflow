import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:taskflow/features/auth/domain/entities/user_entity.dart';
import 'package:taskflow/core/errors/failures.dart';

const _tokenKey = 'auth_token';
const _nameKey = 'auth_name';
const _emailKey = 'auth_email';
const _userIdKey = 'auth_user_id';

@lazySingleton
class AuthLocalDataSource {
  final SharedPreferences _prefs;
  final _uuid = const Uuid();

  AuthLocalDataSource(this._prefs);

  Future<UserEntity> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    // Mock validation — accept any email with password >= 6 chars
    if (password.length < 6) {
      throw const AuthFailure('Invalid credentials. Please try again.');
    }

    final userId = _uuid.v4();
    final token = 'mock_jwt_${_uuid.v4()}';
    final name = email.split('@').first;

    await _prefs.setString(_tokenKey, token);
    await _prefs.setString(_emailKey, email);
    await _prefs.setString(_nameKey, name);
    await _prefs.setString(_userIdKey, userId);

    return UserEntity(id: userId, name: name, email: email, token: token);
  }

  Future<UserEntity> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    if (password.length < 6) {
      throw const AuthFailure('Password must be at least 6 characters.');
    }

    final userId = _uuid.v4();
    final token = 'mock_jwt_${_uuid.v4()}';

    await _prefs.setString(_tokenKey, token);
    await _prefs.setString(_emailKey, email);
    await _prefs.setString(_nameKey, name);
    await _prefs.setString(_userIdKey, userId);

    return UserEntity(id: userId, name: name, email: email, token: token);
  }

  Future<void> logout() async {
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_emailKey);
    await _prefs.remove(_nameKey);
    await _prefs.remove(_userIdKey);
  }

  Future<UserEntity?> getLoggedInUser() async {
    final token = _prefs.getString(_tokenKey);
    final email = _prefs.getString(_emailKey);
    final name = _prefs.getString(_nameKey);
    final userId = _prefs.getString(_userIdKey);

    if (token == null || email == null) return null;
    return UserEntity(
      id: userId ?? '',
      name: name ?? '',
      email: email,
      token: token,
    );
  }
}
