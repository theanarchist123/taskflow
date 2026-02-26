// GENERATED CODE - This file will be overwritten by build_runner
// Run: flutter pub run build_runner build --delete-conflicting-outputs

// @dart=2.12

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i1;
import 'package:injectable/injectable.dart' as _i2;
import 'package:shared_preferences/shared_preferences.dart' as _i3;

import 'package:taskflow/core/network/dio_client.dart' as _i4;
import 'package:taskflow/core/theme/theme_bloc.dart' as _i5;
import 'package:taskflow/features/auth/data/datasources/auth_local_datasource.dart' as _i6;
import 'package:taskflow/features/auth/data/repositories/auth_repository_impl.dart' as _i7;
import 'package:taskflow/features/auth/domain/repositories/auth_repository.dart' as _i8;
import 'package:taskflow/features/auth/domain/usecases/auth_usecases.dart' as _i9;
import 'package:taskflow/features/auth/presentation/bloc/auth_bloc.dart' as _i10;
import 'package:taskflow/features/tasks/data/datasources/task_remote_datasource.dart' as _i11;
import 'package:taskflow/features/tasks/data/repositories/task_repository_impl.dart' as _i12;
import 'package:taskflow/features/tasks/domain/repositories/task_repository.dart' as _i13;
import 'package:taskflow/features/tasks/domain/usecases/task_usecases.dart' as _i14;
import 'package:taskflow/features/tasks/presentation/bloc/task_bloc.dart' as _i15;

extension GetItInjectableX on _i1.GetIt {
  _i1.GetIt init({
    String? environment,
    _i2.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i2.GetItHelper(this, environment, environmentFilter);

    // Core
    gh.lazySingleton<_i4.DioClient>(() => _i4.DioClient());
    gh.factory<_i5.ThemeBloc>(
      () => _i5.ThemeBloc(this<_i3.SharedPreferences>()),
    );

    // Auth - Data
    gh.lazySingleton<_i6.AuthLocalDataSource>(
      () => _i6.AuthLocalDataSource(this<_i3.SharedPreferences>()),
    );
    gh.lazySingleton<_i8.AuthRepository>(
      () => _i7.AuthRepositoryImpl(this<_i6.AuthLocalDataSource>()),
    );

    // Auth - Domain
    gh.factory<_i9.LoginUseCase>(
      () => _i9.LoginUseCase(this<_i8.AuthRepository>()),
    );
    gh.factory<_i9.RegisterUseCase>(
      () => _i9.RegisterUseCase(this<_i8.AuthRepository>()),
    );
    gh.factory<_i9.LogoutUseCase>(
      () => _i9.LogoutUseCase(this<_i8.AuthRepository>()),
    );
    gh.factory<_i9.GetLoggedInUserUseCase>(
      () => _i9.GetLoggedInUserUseCase(this<_i8.AuthRepository>()),
    );

    // Auth - Presentation
    gh.factory<_i10.AuthBloc>(
      () => _i10.AuthBloc(
        this<_i9.LoginUseCase>(),
        this<_i9.RegisterUseCase>(),
        this<_i9.LogoutUseCase>(),
        this<_i9.GetLoggedInUserUseCase>(),
      ),
    );

    // Tasks - Data
    gh.lazySingleton<_i11.TaskRemoteDataSource>(
      () => _i11.TaskRemoteDataSource(this<_i4.DioClient>()),
    );
    gh.lazySingleton<_i13.TaskRepository>(
      () => _i12.TaskRepositoryImpl(this<_i11.TaskRemoteDataSource>()),
    );

    // Tasks - Domain
    gh.factory<_i14.GetTasksUseCase>(
      () => _i14.GetTasksUseCase(this<_i13.TaskRepository>()),
    );
    gh.factory<_i14.GetTaskByIdUseCase>(
      () => _i14.GetTaskByIdUseCase(this<_i13.TaskRepository>()),
    );
    gh.factory<_i14.CreateTaskUseCase>(
      () => _i14.CreateTaskUseCase(this<_i13.TaskRepository>()),
    );
    gh.factory<_i14.UpdateTaskUseCase>(
      () => _i14.UpdateTaskUseCase(this<_i13.TaskRepository>()),
    );
    gh.factory<_i14.DeleteTaskUseCase>(
      () => _i14.DeleteTaskUseCase(this<_i13.TaskRepository>()),
    );

    // Tasks - Presentation
    gh.factory<_i15.TaskBloc>(
      () => _i15.TaskBloc(
        this<_i14.GetTasksUseCase>(),
        this<_i14.CreateTaskUseCase>(),
        this<_i14.UpdateTaskUseCase>(),
        this<_i14.DeleteTaskUseCase>(),
      ),
    );

    return this;
  }
}
