import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/error_text.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/page.dart';
import '../auth/presentation/auth_controller.dart';
import '../auth/presentation/auth_scaffold.dart';
import '../payments/presentation/payment_flow_screen.dart' show urlOpenerProvider;
import 'support.dart';

/// Aide : appeler ou écrire à l'assistance, envoyer un message, consulter les pages d'information.
class HelpScreen extends ConsumerStatefulWidget {
  const HelpScreen({super.key});

  @override
  ConsumerState<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends ConsumerState<HelpScreen> {
  late final _user = ref.read(authControllerProvider).value;
  late final _name = TextEditingController(text: _user?.name ?? '');
  late final _email = TextEditingController(text: _user?.email ?? '');
  final _message = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    if (_name.text.trim().isEmpty || !_email.text.contains('@') || _message.text.trim().length < 10) {
      setState(() => _error = l10n.helpIncomplete);

      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(supportRepositoryProvider).contact(name: _name.text.trim(), email: _email.text.trim(), message: _message.text.trim());
      if (mounted) {
        _message.clear();
        showMessage(context, l10n.helpSent);
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final phone = ref.watch(supportPhoneProvider).value?.replaceAll(RegExp(r'[^0-9+]'), '');
    final open = ref.read(urlOpenerProvider);

    return AppPage(title: l10n.accountHelp, children: [
      Card(
        child: Column(children: [
          if (phone != null && phone.isNotEmpty) ...[
            ListTile(key: const Key('help-call'), leading: const Icon(Icons.call_outlined), title: Text(l10n.helpCall), subtitle: Text(phone), onTap: () => open(Uri(scheme: 'tel', path: phone))),
            ListTile(key: const Key('help-whatsapp'), leading: const Icon(Icons.chat_rounded), title: const Text('WhatsApp'), onTap: () => open(Uri.https('wa.me', '/${phone.replaceAll('+', '')}'))),
          ],
          ListTile(leading: const Icon(Icons.quiz_outlined), title: Text(l10n.helpFaq), trailing: const Icon(Icons.open_in_new_rounded, size: 18), onTap: () => open(AppConfig.sitePage('/aide'))),
        ]),
      ),
      const SizedBox(height: 22),
      Text(l10n.helpWrite, style: theme.textTheme.titleMedium),
      const SizedBox(height: 12),
      if (_error != null) AuthErrorBanner(_error!),
      TextField(key: const Key('help-name'), controller: _name, decoration: InputDecoration(hintText: l10n.helpName)),
      const SizedBox(height: 10),
      TextField(key: const Key('help-email'), controller: _email, keyboardType: TextInputType.emailAddress, autocorrect: false, decoration: const InputDecoration(hintText: 'E-mail')),
      const SizedBox(height: 10),
      TextField(key: const Key('help-message'), controller: _message, minLines: 4, maxLines: 8, maxLength: 3000, decoration: InputDecoration(hintText: l10n.messagesHint)),
      const SizedBox(height: 8),
      FilledButton(key: const Key('help-send'), onPressed: _busy ? null : _send, child: Text(_busy ? l10n.saving : l10n.messagesSend)),
    ]);
  }
}

/// « Retrouver ma réservation » sans compte : numéro et e-mail, puis la page de la réservation.
class FindBookingScreen extends ConsumerStatefulWidget {
  const FindBookingScreen({super.key});

  @override
  ConsumerState<FindBookingScreen> createState() => _FindBookingScreenState();
}

class _FindBookingScreenState extends ConsumerState<FindBookingScreen> {
  final _reference = TextEditingController();
  final _email = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _reference.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _find() async {
    final l10n = AppLocalizations.of(context);
    if (_reference.text.trim().isEmpty || !_email.text.contains('@')) {
      setState(() => _error = l10n.findIncomplete);

      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final token = await ref.read(supportRepositoryProvider).findBooking(_reference.text.trim(), _email.text.trim());
      if (token.isNotEmpty) await ref.read(urlOpenerProvider)(AppConfig.sitePage('/bookings/${Uri.encodeComponent(token)}'));
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppPage(title: l10n.findTitle, children: [
      Text(l10n.findHelp, style: Theme.of(context).textTheme.bodyMedium),
      const SizedBox(height: 16),
      if (_error != null) AuthErrorBanner(_error!),
      TextField(key: const Key('find-reference'), controller: _reference, autocorrect: false, textCapitalization: TextCapitalization.characters, decoration: InputDecoration(hintText: l10n.findReference)),
      const SizedBox(height: 10),
      TextField(key: const Key('find-email'), controller: _email, keyboardType: TextInputType.emailAddress, autocorrect: false, decoration: const InputDecoration(hintText: 'E-mail')),
      const SizedBox(height: 16),
      FilledButton(key: const Key('find-submit'), onPressed: _busy ? null : _find, child: Text(_busy ? l10n.saving : l10n.findSubmit)),
    ]);
  }
}
