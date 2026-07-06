import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_colors.dart';

/// Consistent back arrow for secondary screens.
class BackLeading extends StatelessWidget {
  const BackLeading({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.primary),
      onPressed: onPressed ?? () => context.pop(),
    );
  }
}
