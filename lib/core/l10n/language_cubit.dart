import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageCubit extends Cubit<Locale> {
  static const String _prefsKey = 'selected_language';
  final SharedPreferences _prefs;

  LanguageCubit(this._prefs) : super(const Locale('en'));

  Future<void> setLocale(Locale locale) async {
    await _prefs.setString(_prefsKey, locale.languageCode);
    emit(locale);
  }

  Future<void> loadSavedLanguage() async {
    final savedLanguage = _prefs.getString(_prefsKey);
    if (savedLanguage != null) {
      emit(Locale(savedLanguage));
    }
  }

  String getCurrentLanguageName() {
    switch (state.languageCode) {
      case 'en':
        return 'English';
      case 'ru':
        return 'Русский';
      case 'uz':
        return 'O\'zbek';
      default:
        return 'English';
    }
  }
}
