import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:tunisia_explorer/app/router/app_router.dart';
import 'package:tunisia_explorer/core/constants/app_colors.dart';
import 'package:tunisia_explorer/core/constants/app_sizes.dart';
import 'package:tunisia_explorer/core/providers/profile_setup_local_provider.dart';
import 'package:tunisia_explorer/core/providers/user_profile_repo_provider.dart';
import 'package:tunisia_explorer/core/utils/app_feedback.dart';
import 'package:tunisia_explorer/core/widgets/expituni_header.dart';
import 'package:tunisia_explorer/features/auth/presentation/providers/auth_providers.dart';
import 'package:tunisia_explorer/features/auth/data/user_profile_repository.dart';

/// Étape 2 de l'inscription — conversation fun pour personnaliser l'expérience.
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _pageController = PageController();
  int _step = 0;
  bool _saving = false;

  String? _travelerType;
  final _travelerOtherController = TextEditingController();

  String? _primaryInterest;
  final _interestOtherController = TextEditingController();

  String? _companionType;
  final _companionOtherController = TextEditingController();

  String? _homeCity;
  final _cityOtherController = TextEditingController();

  static const _travelerOptions = [
    ('local', 'Je suis tunisien(ne) — je connais les bons plans'),
    ('traveler', 'Je suis de passage — je veux tout découvrir'),
    ('expat', 'J\'habite ici mais je viens d\'ailleurs'),
    ('other', 'Autre'),
  ];

  static const _interestOptions = [
    ('restaurants', 'Restaurants & gastronomie'),
    ('museums', 'Musées & culture'),
    ('activities', 'Activités & aventures'),
    ('beaches', 'Plages & détente'),
    ('hidden_gems', 'Trésors cachés & secrets'),
    ('nightlife', 'Vie nocturne'),
    ('other', 'Autre'),
  ];

  static const _companionOptions = [
    ('solo', 'En solo — liberté totale'),
    ('couple', 'En couple — romantique'),
    ('family', 'En famille — avec les enfants'),
    ('friends', 'Entre amis — on s\'amuse'),
    ('other', 'Autre'),
  ];

  static const _cityOptions = [
    ('Tunis', 'Tunis'),
    ('Sousse', 'Sousse'),
    ('Hammamet', 'Hammamet'),
    ('Djerba', 'Djerba'),
    ('Sfax', 'Sfax'),
    ('other', 'Autre ville'),
  ];

  static const _prompts = [
    'Salut ! 👋 Dis-moi, tu explores la Tunisie en tant que…',
    'Super ! Et qu\'est-ce qui t\'attire le plus ?',
    'Parfait ! Tu voyages plutôt…',
    'Dernière question — tu es basé(e) où ?',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _travelerOtherController.dispose();
    _interestOtherController.dispose();
    _companionOtherController.dispose();
    _cityOtherController.dispose();
    super.dispose();
  }

  bool get _canContinue {
    return switch (_step) {
      0 => _travelerType != null && (_travelerType != 'other' || _travelerOtherController.text.trim().isNotEmpty),
      1 => _primaryInterest != null && (_primaryInterest != 'other' || _interestOtherController.text.trim().isNotEmpty),
      2 => _companionType != null && (_companionType != 'other' || _companionOtherController.text.trim().isNotEmpty),
      3 => _homeCity != null && (_homeCity != 'other' || _cityOtherController.text.trim().isNotEmpty),
      _ => false,
    };
  }

  Future<void> _finish() async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) return;

    setState(() => _saving = true);
    try {
      await ref.read(userProfileRepositoryProvider).completeProfileSetup(
            uid: user.uid,
            email: user.email,
            displayName: user.displayName,
            data: UserProfileData(
              travelerType: _travelerType,
              travelerTypeOther: _travelerType == 'other' ? _travelerOtherController.text.trim() : null,
              primaryInterest: _primaryInterest,
              primaryInterestOther: _primaryInterest == 'other' ? _interestOtherController.text.trim() : null,
              companionType: _companionType,
              companionTypeOther: _companionType == 'other' ? _companionOtherController.text.trim() : null,
              homeCity: _homeCity,
              homeCityOther: _homeCity == 'other' ? _cityOtherController.text.trim() : null,
            ),
          );

      // Mark complete locally first so the router won't bounce back to setup.
      await ref.read(profileSetupLocalProvider.notifier).markComplete();

      if (!mounted) return;
      AppFeedback.snack(context, 'Profil personnalisé — bon voyage ! 🎉');
      context.go(AppRoutes.home);
    } catch (e) {
      if (mounted) {
        AppFeedback.snack(context, 'Erreur : $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _next() {
    if (!_canContinue) return;
    if (_step == 3) {
      _finish();
      return;
    }
    _pageController.nextPage(duration: 350.ms, curve: Curves.easeOutCubic);
  }

  void _back() {
    if (_step > 0) {
      _pageController.previousPage(duration: 300.ms, curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final name = user?.displayName ?? 'Explorateur';

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            ExpituniHeader(showBack: _step > 0, onBack: _back),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enchanté, $name !',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Personnalisons ton ExpiTuni en 4 petites questions',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: (_step + 1) / 4,
                    backgroundColor: AppColors.navHighlight,
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _step = i),
                children: [
                  _StepPage(
                    prompt: _prompts[0],
                    child: _DropdownStep(
                      value: _travelerType,
                      options: _travelerOptions,
                      onChanged: (v) => setState(() => _travelerType = v),
                      otherController: _travelerOtherController,
                      onOtherChanged: () => setState(() {}),
                    ),
                  ),
                  _StepPage(
                    prompt: _prompts[1],
                    child: _DropdownStep(
                      value: _primaryInterest,
                      options: _interestOptions,
                      onChanged: (v) => setState(() => _primaryInterest = v),
                      otherController: _interestOtherController,
                      onOtherChanged: () => setState(() {}),
                    ),
                  ),
                  _StepPage(
                    prompt: _prompts[2],
                    child: _DropdownStep(
                      value: _companionType,
                      options: _companionOptions,
                      onChanged: (v) => setState(() => _companionType = v),
                      otherController: _companionOtherController,
                      onOtherChanged: () => setState(() {}),
                    ),
                  ),
                  _StepPage(
                    prompt: _prompts[3],
                    child: _DropdownStep(
                      value: _homeCity,
                      options: _cityOptions,
                      onChanged: (v) => setState(() => _homeCity = v),
                      otherController: _cityOtherController,
                      onOtherChanged: () => setState(() {}),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.lg),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: !_canContinue || _saving ? null : _next,
                  child: _saving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(_step == 3 ? 'C\'est parti ! 🚀' : 'Continuer'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepPage extends StatelessWidget {
  const _StepPage({required this.prompt, required this.child});

  final String prompt;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            prompt,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
          ).animate().fadeIn(duration: 300.ms).slideX(begin: 0.05),
          const SizedBox(height: AppSizes.lg),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _DropdownStep extends StatelessWidget {
  const _DropdownStep({
    required this.value,
    required this.options,
    required this.onChanged,
    required this.otherController,
    required this.onOtherChanged,
  });

  final String? value;
  final List<(String, String)> options;
  final ValueChanged<String?> onChanged;
  final TextEditingController otherController;
  final VoidCallback onOtherChanged;

  @override
  Widget build(BuildContext context) {
    final showOther = value == 'other';

    return ListView(
      children: [
        DropdownButtonFormField<String>(
          value: value,
          decoration: const InputDecoration(
            labelText: 'Choisis une option',
            border: OutlineInputBorder(),
          ),
          items: options
              .map((o) => DropdownMenuItem(value: o.$1, child: Text(o.$2)))
              .toList(),
          onChanged: onChanged,
        ),
        if (showOther) ...[
          const SizedBox(height: AppSizes.md),
          TextField(
            controller: otherController,
            onChanged: (_) => onOtherChanged(),
            decoration: const InputDecoration(
              labelText: 'Dis-nous en plus…',
              hintText: 'Écris ta réponse ici',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ],
    );
  }
}
