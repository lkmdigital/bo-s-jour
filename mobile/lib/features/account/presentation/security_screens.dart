import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error_text.dart';
import '../../../core/theme/brand.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/page.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/auth_scaffold.dart';
import '../data/account_repository.dart';

class PasswordScreen extends ConsumerStatefulWidget {
  const PasswordScreen({super.key});

  @override
  ConsumerState<PasswordScreen> createState() => _PasswordScreenState();
}

class _PasswordScreenState extends ConsumerState<PasswordScreen> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (_next.text.length < 8) {
      setState(() => _error = l10n.passwordTooShort);

      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(accountRepositoryProvider).changePassword(_current.text, _next.text);
      if (!mounted) return;
      showMessage(context, l10n.passwordChanged);
      context.pop();
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppPage(title: l10n.passwordTitle, children: [
      if (_error != null) AuthErrorBanner(_error!),
      FieldLabel(l10n.passwordCurrent),
      TextField(key: const Key('password-current'), controller: _current, obscureText: true),
      const SizedBox(height: 14),
      FieldLabel(l10n.passwordNew),
      TextField(key: const Key('password-new'), controller: _next, obscureText: true),
      const SizedBox(height: 22),
      FilledButton(key: const Key('password-save'), onPressed: _busy ? null : _save, child: Text(_busy ? l10n.saving : l10n.save)),
    ]);
  }
}

/// Suppression du compte (exigée par l'App Store et Google Play) : on explique, on demande une preuve, on confirme.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _proof = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _proof.dispose();
    super.dispose();
  }

  Future<void> _delete(bool social) async {
    final l10n = AppLocalizations.of(context);
    if (_proof.text.trim().isEmpty) {
      setState(() => _error = social ? l10n.deleteTypeWord : l10n.deleteNeedPassword);

      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.deleteConfirmTitle),
        content: Text(l10n.deleteConfirmText),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(l10n.keepAccount)),
          FilledButton(key: const Key('delete-confirm'), style: FilledButton.styleFrom(minimumSize: const Size(0, 44), backgroundColor: const Color(0xFFB42318)), onPressed: () => Navigator.pop(dialog, true), child: Text(l10n.deleteAction)),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      await ref.read(accountRepositoryProvider).deleteAccount(password: social ? null : _proof.text, confirmation: social ? _proof.text.trim() : null);
      await ref.read(authControllerProvider.notifier).logout();
      router.go('/');
      messenger.showSnackBar(SnackBar(content: Text(l10n.deleteDone)));
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = errorText(e, l10n);
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final social = ref.watch(profileDataProvider).value?['oauth_provider'] != null;

    return AppPage(title: l10n.deleteTitle, children: [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: const Color(0xFFFFF1F1), borderRadius: BorderRadius.circular(16)),
        child: Text(l10n.deleteExplain, style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
      ),
      const SizedBox(height: 20),
      if (_error != null) AuthErrorBanner(_error!),
      FieldLabel(social ? l10n.deleteTypeWord : l10n.passwordCurrent),
      TextField(key: const Key('delete-proof'), controller: _proof, obscureText: !social),
      const SizedBox(height: 22),
      OutlinedButton(
        key: const Key('delete-submit'),
        style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFB42318), side: const BorderSide(color: Color(0xFFB42318))),
        onPressed: _busy ? null : () => _delete(social),
        child: Text(_busy ? l10n.saving : l10n.deleteAction),
      ),
      const SizedBox(height: 8),
      Center(child: Text(l10n.deleteKept, textAlign: TextAlign.center, style: theme.textTheme.bodySmall?.copyWith(color: Brand.textMuted))),
    ]);
  }
}
