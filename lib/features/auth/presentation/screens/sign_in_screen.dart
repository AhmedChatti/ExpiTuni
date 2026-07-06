import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_animate/flutter_animate.dart';

import 'package:go_router/go_router.dart';

import 'package:intl/intl.dart';



import 'package:tunisia_explorer/core/constants/app_colors.dart';

import 'package:tunisia_explorer/core/constants/app_sizes.dart';

import 'package:tunisia_explorer/core/providers/user_profile_provider.dart';

import 'package:tunisia_explorer/core/utils/validators.dart';

import 'package:tunisia_explorer/core/widgets/app_buttons.dart';

import 'package:tunisia_explorer/core/utils/app_feedback.dart';

import 'package:tunisia_explorer/features/auth/presentation/providers/auth_providers.dart';

import 'package:tunisia_explorer/l10n/app_localizations.dart';



/// Email/password and social sign-in screen.

class SignInScreen extends ConsumerStatefulWidget {

  const SignInScreen({super.key});



  @override

  ConsumerState<SignInScreen> createState() => _SignInScreenState();

}



class _SignInScreenState extends ConsumerState<SignInScreen> {

  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();

  final _passwordController = TextEditingController();

  final _confirmPasswordController = TextEditingController();

  final _usernameController = TextEditingController();

  DateTime? _dateOfBirth;

  bool _isLoading = false;

  bool _isSignUp = false;



  @override

  void dispose() {

    _emailController.dispose();

    _passwordController.dispose();

    _confirmPasswordController.dispose();

    _usernameController.dispose();

    super.dispose();

  }



  Future<void> _pickDateOfBirth() async {

    final now = DateTime.now();

    final picked = await showDatePicker(

      context: context,

      initialDate: DateTime(now.year - 20),

      firstDate: DateTime(1940),

      lastDate: now,

      helpText: AppLocalizations.of(context).dateOfBirth,

    );

    if (picked != null) setState(() => _dateOfBirth = picked);

  }



  Future<void> _afterAuthSuccess() async {

    ref.invalidate(userProfileProvider);

    if (!context.mounted) return;

    context.go('/profile-setup');

  }



  Future<void> _submit() async {

    if (!_formKey.currentState!.validate()) return;

    if (_isSignUp && _dateOfBirth == null) {

      AppFeedback.snack(context, AppLocalizations.of(context).dobRequired, isError: true);

      return;

    }



    setState(() => _isLoading = true);

    final repo = ref.read(authRepositoryProvider);

    final result = _isSignUp

        ? await repo.signUpWithEmail(

            email: _emailController.text,

            password: _passwordController.text,

            displayName: _usernameController.text.trim(),

            username: _usernameController.text.trim(),

            dateOfBirth: _dateOfBirth != null ? DateFormat('yyyy-MM-dd').format(_dateOfBirth!) : null,

          )

        : await repo.signInWithEmail(

            email: _emailController.text,

            password: _passwordController.text,

          );



    if (!mounted) return;

    setState(() => _isLoading = false);



    result.when(

      success: (_) async {

        if (_isSignUp) {

          await _afterAuthSuccess();

        } else {

          final profile = ref.read(userProfileProvider).valueOrNull;

          if (profile?.profileSetupComplete != true) {

            await _afterAuthSuccess();

          } else {

            AppFeedback.snack(context, 'Bon retour !');

            if (context.mounted) context.pop();

          }

        }

      },

      onFailure: (failure) {

        AppFeedback.snack(context, failure.message, isError: true);

      },

    );

  }



  Future<void> _signInWithGoogle() async {

    setState(() => _isLoading = true);

    final result = await ref.read(authRepositoryProvider).signInWithGoogle();

    if (!mounted) return;

    setState(() => _isLoading = false);

    result.when(

      success: (_) async {

        ref.invalidate(userProfileProvider);

        await Future<void>.delayed(const Duration(milliseconds: 400));

        final profile = ref.read(userProfileProvider).valueOrNull;

        if (profile?.profileSetupComplete != true) {

          if (context.mounted) context.go('/profile-setup');

        } else {

          AppFeedback.snack(context, 'Connecté avec Google — bienvenue !');

          if (context.mounted) context.pop();

        }

      },

      onFailure: (failure) {

        AppFeedback.snack(context, failure.message, isError: true);

      },

    );

  }



  @override

  Widget build(BuildContext context) {

    final l10n = AppLocalizations.of(context);



    return Scaffold(

      backgroundColor: AppColors.surface,

      appBar: AppBar(

        backgroundColor: AppColors.surface,

        leading: IconButton(

          icon: const Icon(Icons.arrow_back_ios_new),

          onPressed: () => context.pop(),

        ),

        title: Text(_isSignUp ? l10n.signUpTitle : l10n.signIn),

      ),

      body: SafeArea(

        child: SingleChildScrollView(

          padding: const EdgeInsets.all(AppSizes.lg),

          child: Form(

            key: _formKey,

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [

                const SizedBox(height: AppSizes.md),

                Text(

                  _isSignUp ? l10n.signUpTitle : l10n.welcomeBack,

                  style: Theme.of(context).textTheme.displayLarge,

                ).animate().fadeIn().slideY(begin: 0.2),

                const SizedBox(height: AppSizes.sm),

                Text(

                  l10n.tagline,

                  style: Theme.of(context).textTheme.bodyLarge,

                ).animate().fadeIn(delay: 100.ms),

                const SizedBox(height: AppSizes.xl),

                if (_isSignUp) ...[

                  TextFormField(

                    controller: _usernameController,

                    decoration: InputDecoration(labelText: l10n.username),

                    validator: Validators.username,

                  ),

                  const SizedBox(height: AppSizes.md),

                ],

                TextFormField(

                  controller: _emailController,

                  keyboardType: TextInputType.emailAddress,

                  decoration: InputDecoration(labelText: l10n.email),

                  validator: Validators.email,

                ),

                const SizedBox(height: AppSizes.md),

                TextFormField(

                  controller: _passwordController,

                  obscureText: true,

                  decoration: InputDecoration(labelText: l10n.password),

                  validator: Validators.password,

                ),

                if (_isSignUp) ...[

                  const SizedBox(height: AppSizes.md),

                  TextFormField(

                    controller: _confirmPasswordController,

                    obscureText: true,

                    decoration: InputDecoration(labelText: l10n.confirmPassword),

                    validator: (v) => Validators.confirmPassword(v, _passwordController.text),

                  ),

                  const SizedBox(height: AppSizes.md),

                  InkWell(

                    onTap: _pickDateOfBirth,

                    borderRadius: BorderRadius.circular(12),

                    child: InputDecorator(

                      decoration: InputDecoration(

                        labelText: l10n.dateOfBirth,

                        suffixIcon: const Icon(Icons.calendar_today),

                      ),

                      child: Text(

                        _dateOfBirth == null

                            ? 'Sélectionner une date'

                            : DateFormat.yMMMd(Localizations.localeOf(context).languageCode)

                                .format(_dateOfBirth!),

                      ),

                    ),

                  ),

                ],

                const SizedBox(height: AppSizes.lg),

                AppPrimaryButton(

                  label: _isSignUp ? l10n.signUp : l10n.signIn,

                  isLoading: _isLoading,

                  onPressed: _submit,

                ),

                const SizedBox(height: AppSizes.md),

                Text(

                  l10n.orContinueWith,

                  textAlign: TextAlign.center,

                  style: Theme.of(context).textTheme.bodySmall,

                ),

                const SizedBox(height: AppSizes.md),

                AppSecondaryButton(

                  label: l10n.continueWithGoogle,

                  icon: Icons.g_mobiledata,

                  onPressed: _isLoading ? null : _signInWithGoogle,

                ),

                const SizedBox(height: AppSizes.lg),

                TextButton(

                  onPressed: () {

                    setState(() => _isSignUp = !_isSignUp);

                    AppFeedback.snack(

                      context,

                      _isSignUp ? 'Créez votre compte ci-dessous' : 'Connectez-vous avec votre compte',

                    );

                  },

                  child: Text(

                    _isSignUp

                        ? 'Déjà un compte ? ${l10n.signIn}'

                        : 'Nouveau ? ${l10n.signUp}',

                  ),

                ),

              ],

            ),

          ),

        ),

      ),

    );

  }

}


