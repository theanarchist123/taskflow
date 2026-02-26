import 'package:injectable/injectable.dart';
import 'package:taskflow/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:taskflow/features/auth/domain/entities/user_entity.dart';
import 'package:taskflow/features/auth/domain/repositories/auth_repository.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource _dataSource;
  AuthRepositoryImpl(this._dataSource);

  @override
  Future<UserEntity> login({required String email, required String password}) =>
      _dataSource.login(email: email, password: password);

  @override
  Future<UserEntity> register({
    required String name,
    required String email,
    required String password,
  }) => _dataSource.register(name: name, email: email, password: password);

  @override
  Future<void> logout() => _dataSource.logout();

  @override
  Future<UserEntity?> getLoggedInUser() => _dataSource.getLoggedInUser();
}
