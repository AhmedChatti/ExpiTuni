import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import 'language_dropdown.dart';
import '../constants/app_assets.dart';

/// Top bar with ExpiTuni logo (left) and language dropdown (right).
class ExpituniHeader extends StatelessWidget {
  const ExpituniHeader({
    super.key,
    this.showBack = false,
    this.onBack,
    this.subtitle,
  });

  final bool showBack;
  final VoidCallback? onBack;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 12, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showBack)
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.primary),
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            ),
          Image.asset(
            AppAssets.logoExpituni,
            height: 52,
            fit: BoxFit.contain,
            alignment: Alignment.centerLeft,
            errorBuilder: (_, __, ___) => Text(
              'ExpiTuni',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(width: AppSizes.sm),
            Expanded(
              child: Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ] else
            const Spacer(),
          const LanguageDropdown(),
        ],
      ),
    );
  }
}
