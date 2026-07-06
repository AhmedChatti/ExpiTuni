import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:tunisia_explorer/core/constants/app_colors.dart';
import 'package:tunisia_explorer/core/constants/app_sizes.dart';
import 'package:tunisia_explorer/core/widgets/expituni_header.dart';

/// Tutoriel interactif — tout en français, avec retour arrière.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({required this.onComplete, super.key});

  final VoidCallback onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _page = 0;

  static const _pages = [
    _OnboardingPage(
      icon: Icons.explore,
      title: 'Bienvenue sur ExpiTuni',
      body: 'La plateforme pour découvrir les meilleurs lieux, activités et trésors de la Tunisie.',
    ),
    _OnboardingPage(
      icon: Icons.grid_view_rounded,
      title: 'Choisissez une catégorie',
      body: 'Restaurants, musées, plages, activités… comme sur votre app de livraison préférée, mais pour voyager.',
    ),
    _OnboardingPage(
      icon: Icons.filter_alt,
      title: 'Filtrez par ville et thème',
      body: 'Pizza, snorkeling, tyrolienne — trouvez exactement ce que vous cherchez.',
    ),
    _OnboardingPage(
      icon: Icons.favorite,
      title: 'Sauvegardez vos favoris',
      body: 'Créez votre liste personnelle et partagez vos découvertes.',
    ),
    _OnboardingPage(
      icon: Icons.diamond_outlined,
      title: 'Trésors cachés Premium',
      body: 'Débloquez les lieux secrets réservés aux membres Premium.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goBack() {
    if (_page > 0) {
      _pageController.previousPage(duration: 300.ms, curve: Curves.easeOut);
    } else {
      // First page — optional exit or stay
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Complétez le tutoriel ou appuyez sur Passer')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _page == _pages.length - 1;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            ExpituniHeader(
              showBack: true,
              onBack: _goBack,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: widget.onComplete,
                child: const Text('Passer', style: TextStyle(color: AppColors.primary)),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => _pages[i].animate().fadeIn(duration: 400.ms),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (i) => Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == _page ? AppColors.primary : AppColors.primary.withValues(alpha: 0.3),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.lg),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    if (isLast) {
                      widget.onComplete();
                    } else {
                      _pageController.nextPage(duration: 300.ms, curve: Curves.easeOut);
                    }
                  },
                  child: Text(isLast ? 'Commencer l\'aventure' : 'Suivant'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.navHighlight,
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
            ),
            child: Icon(icon, size: 56, color: AppColors.primary),
          ),
          const SizedBox(height: AppSizes.lg),
          Text(
            title,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSizes.md),
          Text(
            body,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
