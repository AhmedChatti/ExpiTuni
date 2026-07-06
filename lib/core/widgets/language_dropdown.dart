import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_colors.dart';
import '../providers/locale_provider.dart';

/// Language selector — top-right dropdown (FR default).
class LanguageDropdown extends ConsumerWidget {
  const LanguageDropdown({super.key});

  static const _labels = {
    'fr': 'FR',
    'en': 'EN',
    'ar': 'AR',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: locale.languageCode,
          icon: const Icon(Icons.keyboard_arrow_down, size: 20, color: AppColors.primary),
          borderRadius: BorderRadius.circular(12),
          items: LocaleNotifier.supported
              .map(
                (l) => DropdownMenuItem(
                  value: l.languageCode,
                  child: Text(
                    _labels[l.languageCode] ?? l.languageCode.toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              )
              .toList(),
          onChanged: (code) {
            if (code != null) {
              ref.read(localeProvider.notifier).setLocale(Locale(code));
            }
          },
        ),
      ),
    );
  }
}
