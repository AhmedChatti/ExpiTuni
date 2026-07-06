import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:tunisia_explorer/core/constants/app_colors.dart';
import 'package:tunisia_explorer/core/data/repositories.dart';
import 'package:tunisia_explorer/core/utils/app_feedback.dart';
import 'package:tunisia_explorer/core/widgets/expituni_header.dart';
import 'package:tunisia_explorer/features/auth/presentation/providers/auth_providers.dart';

/// Formulaire pour proposer un nouveau lieu.
class SubmitPlaceScreen extends ConsumerStatefulWidget {
  const SubmitPlaceScreen({super.key});

  @override
  ConsumerState<SubmitPlaceScreen> createState() => _SubmitPlaceScreenState();
}

class _SubmitPlaceScreenState extends ConsumerState<SubmitPlaceScreen> {
  final _nameController = TextEditingController();
  final _cityController = TextEditingController();
  final _descController = TextEditingController();
  String _category = 'restaurant';
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) {
      context.push('/sign-in');
      return;
    }
    setState(() => _loading = true);
    final result = await ref.read(submissionsRepositoryProvider).submitNewPlace(
          userId: user.uid,
          proposedData: {
            'name': {'ar': _nameController.text, 'fr': _nameController.text, 'en': _nameController.text},
            'description': {'ar': _descController.text, 'fr': _descController.text, 'en': _descController.text},
            'category': _category,
            'city': _cityController.text,
            'governorate': _cityController.text,
          },
        );
    if (!mounted) return;
    setState(() => _loading = false);
    result.when(
      success: (_) async {
        await AppFeedback.thankYouDialog(
          context,
          title: 'Merci !',
          message: 'Votre lieu a été soumis pour validation. Nous vous préviendrons une fois approuvé.',
        );
        if (context.mounted) context.pop();
      },
      onFailure: (f) => AppFeedback.snack(context, f.message, isError: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            ExpituniHeader(showBack: true, onBack: () => context.pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Proposer un lieu',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  const Text('Votre proposition sera examinée par notre équipe avant publication.'),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Nom du lieu'),
                  ),
                  TextField(
                    controller: _cityController,
                    decoration: const InputDecoration(labelText: 'Ville'),
                  ),
                  DropdownButtonFormField<String>(
                    value: _category,
                    items: const [
                      DropdownMenuItem(value: 'restaurant', child: Text('Restaurant')),
                      DropdownMenuItem(value: 'beach', child: Text('Plage')),
                      DropdownMenuItem(value: 'museum', child: Text('Musée')),
                      DropdownMenuItem(value: 'hidden_gem', child: Text('Trésor caché')),
                    ],
                    onChanged: (v) => setState(() => _category = v ?? 'restaurant'),
                    decoration: const InputDecoration(labelText: 'Catégorie'),
                  ),
                  TextField(
                    controller: _descController,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                    onPressed: _loading ? null : _submit,
                    child: _loading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Soumettre pour validation'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
