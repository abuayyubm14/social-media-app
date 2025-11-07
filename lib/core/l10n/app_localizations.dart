import 'package:flutter/material.dart';

import 'package:social_media_app/core/l10n/app_localizations_delegate.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const delegate = AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('en', ''), // English
    Locale('ru', ''), // Russian
    Locale('uz', ''), // Uzbek
  ];

  static final Map<String, String> _localizedValues = {
    // English
    'en_app_name': 'Social Media App',
    'en_home': 'Home',
    'en_profile': 'Profile',
    'en_settings': 'Settings',
    'en_feed': 'Feed',
    'en_post': 'Post',
    'en_likes': 'Likes',
    'en_comments': 'Comments',
    'en_share': 'Share',
    'en_follow': 'Follow',
    'en_unfollow': 'Unfollow',
    'en_edit_profile': 'Edit Profile',
    'en_logout': 'Logout',
    'en_language': 'Language',

    // Russian
    'ru_app_name': 'Социальная сеть',
    'ru_home': 'Главная',
    'ru_profile': 'Профиль',
    'ru_settings': 'Настройки',
    'ru_feed': 'Лента',
    'ru_post': 'Пост',
    'ru_likes': 'Лайки',
    'ru_comments': 'Комментарии',
    'ru_share': 'Поделиться',
    'ru_follow': 'Подписаться',
    'ru_unfollow': 'Отписаться',
    'ru_edit_profile': 'Редактировать профиль',
    'ru_logout': 'Выйти',
    'ru_language': 'Язык',

    // Uzbek
    'uz_app_name': 'Ijtimoiy tarmoq',
    'uz_home': 'Asosiy',
    'uz_profile': 'Profil',
    'uz_settings': 'Sozlamalar',
    'uz_feed': 'Yangiliklar',
    'uz_post': 'Post',
    'uz_likes': 'Yoqdi',
    'uz_comments': 'Izohlar',
    'uz_share': 'Ulashish',
    'uz_follow': 'Obuna bo\'lish',
    'uz_unfollow': 'Obunani bekor qilish',
    'uz_edit_profile': 'Profilni tahrirlash',
    'uz_logout': 'Chiqish',
    'uz_language': 'Til',
  };

  String get appName =>
      _localizedValues['${locale.languageCode}_app_name'] ?? '';
  String get home => _localizedValues['${locale.languageCode}_home'] ?? '';
  String get profile =>
      _localizedValues['${locale.languageCode}_profile'] ?? '';
  String get settings =>
      _localizedValues['${locale.languageCode}_settings'] ?? '';
  String get feed => _localizedValues['${locale.languageCode}_feed'] ?? '';
  String get post => _localizedValues['${locale.languageCode}_post'] ?? '';
  String get likes => _localizedValues['${locale.languageCode}_likes'] ?? '';
  String get comments =>
      _localizedValues['${locale.languageCode}_comments'] ?? '';
  String get share => _localizedValues['${locale.languageCode}_share'] ?? '';
  String get follow => _localizedValues['${locale.languageCode}_follow'] ?? '';
  String get unfollow =>
      _localizedValues['${locale.languageCode}_unfollow'] ?? '';
  String get editProfile =>
      _localizedValues['${locale.languageCode}_edit_profile'] ?? '';
  String get logout => _localizedValues['${locale.languageCode}_logout'] ?? '';
  String get language =>
      _localizedValues['${locale.languageCode}_language'] ?? '';
}
