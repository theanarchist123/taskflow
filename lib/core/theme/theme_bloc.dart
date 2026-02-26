import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'theme_event.dart';
part 'theme_state.dart';

const _themeKey = 'app_theme_mode';

@injectable
class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  final SharedPreferences _prefs;

  ThemeBloc(this._prefs) : super(ThemeState(themeMode: ThemeMode.system)) {
    on<LoadThemeEvent>(_onLoad);
    on<ToggleThemeEvent>(_onToggle);
  }

  void _onLoad(LoadThemeEvent event, Emitter<ThemeState> emit) {
    final saved = _prefs.getString(_themeKey);
    ThemeMode mode = ThemeMode.system;
    if (saved == 'dark') mode = ThemeMode.dark;
    if (saved == 'light') mode = ThemeMode.light;
    emit(ThemeState(themeMode: mode));
  }

  void _onToggle(ToggleThemeEvent event, Emitter<ThemeState> emit) {
    final newMode =
        state.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _prefs.setString(_themeKey, newMode == ThemeMode.dark ? 'dark' : 'light');
    emit(ThemeState(themeMode: newMode));
  }
}
