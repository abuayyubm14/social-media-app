import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/l10n/language_cubit.dart';

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.language),
      onSelected: (String languageCode) {
        context.read<LanguageCubit>().setLocale(Locale(languageCode));
      },
      itemBuilder: (BuildContext context) => [
        _buildLanguageItem(
          languageCode: 'en',
          languageName: 'English',
          currentLanguage: context.read<LanguageCubit>().state.languageCode,
        ),
        _buildLanguageItem(
          languageCode: 'ru',
          languageName: 'Русский',
          currentLanguage: context.read<LanguageCubit>().state.languageCode,
        ),
        _buildLanguageItem(
          languageCode: 'uz',
          languageName: 'O\'zbek',
          currentLanguage: context.read<LanguageCubit>().state.languageCode,
        ),
      ],
    );
  }

  PopupMenuItem<String> _buildLanguageItem({
    required String languageCode,
    required String languageName,
    required String currentLanguage,
  }) {
    return PopupMenuItem<String>(
      value: languageCode,
      child: Row(
        children: [
          if (languageCode == currentLanguage)
            const Icon(Icons.check, size: 20)
          else
            const SizedBox(width: 20),
          const SizedBox(width: 8),
          Text(languageName),
        ],
      ),
    );
  }
}
