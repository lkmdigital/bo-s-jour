import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error_text.dart';
import '../../../core/json.dart';
import '../../../core/theme/brand.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/page.dart';
import '../../accommodations/presentation/accommodation_card.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/auth_scaffold.dart';
import '../data/account_repository.dart';
import 'photo_source.dart';

/// Mes informations : identité, contact, résidence, préférences de contact et photo.
class ProfileEditScreen extends ConsumerWidget {
  const ProfileEditScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(profileDataProvider);

    return AppPage(
      title: l10n.profileTitle,
      children: asyncChildren(context, data, onRetry: () => ref.invalidate(profileDataProvider), builder: (d) => [_ProfileForm(initial: d)]),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.initial});

  final Map<String, dynamic> initial;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  static const _keys = ['first_name', 'last_name', 'phone', 'whatsapp', 'residence_city', 'residence_country'];
  late final Map<String, TextEditingController> _fields = {for (final k in _keys) k: TextEditingController(text: toText(widget.initial[k]) ?? '')};
  late bool _email = widget.initial['notif_email'] == null || toBool(widget.initial['notif_email']);
  late bool _whatsapp = widget.initial['notif_whatsapp'] == null || toBool(widget.initial['notif_whatsapp']);
  late bool _sms = toBool(widget.initial['notif_sms']);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(accountRepositoryProvider).updateProfile({
        for (final e in _fields.entries) e.key: e.value.text.trim().isEmpty ? null : e.value.text.trim(),
        'notif_email': _email,
        'notif_whatsapp': _whatsapp,
        'notif_sms': _sms,
      });
      ref.invalidate(authControllerProvider);
      if (mounted) showMessage(context, l10n.profileSaved);
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e, l10n));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _photo() async {
    final l10n = AppLocalizations.of(context);
    final photo = await pickPhoto(context, ref);
    if (photo == null) return;
    try {
      await ref.read(accountRepositoryProvider).uploadAvatar(photo);
      ref.invalidate(profileDataProvider);
      if (mounted) showMessage(context, l10n.profilePhotoSaved);
    } catch (e) {
      if (mounted) showMessage(context, errorText(e, l10n));
    }
  }

  Widget _field(String key, String label, {TextInputType? keyboard}) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          FieldLabel(label),
          TextField(key: Key('profile-$key'), controller: _fields[key], keyboardType: keyboard, textCapitalization: keyboard == null ? TextCapitalization.words : TextCapitalization.none),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final avatar = toText(widget.initial['avatar']);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Center(
        child: Column(children: [
          ClipOval(child: SizedBox(width: 88, height: 88, child: avatar == null ? Container(color: Brand.surfaceMuted, child: const Icon(Icons.person_rounded, size: 44, color: Brand.textMuted)) : RemoteImage(url: mediaUrl(avatar)))),
          TextButton(key: const Key('profile-photo'), onPressed: _photo, child: Text(l10n.profileChangePhoto)),
        ]),
      ),
      if (_error != null) AuthErrorBanner(_error!),
      _field('first_name', l10n.profileFirstName),
      _field('last_name', l10n.profileLastName),
      _field('phone', l10n.profilePhone, keyboard: TextInputType.phone),
      _field('whatsapp', 'WhatsApp', keyboard: TextInputType.phone),
      _field('residence_city', l10n.profileCity),
      _field('residence_country', l10n.profileCountry),
      Text(l10n.profileContactBy, style: theme.textTheme.titleMedium),
      SwitchListTile(contentPadding: EdgeInsets.zero, activeTrackColor: Brand.red, title: const Text('E-mail'), value: _email, onChanged: (v) => setState(() => _email = v)),
      SwitchListTile(contentPadding: EdgeInsets.zero, activeTrackColor: Brand.red, title: const Text('WhatsApp'), value: _whatsapp, onChanged: (v) => setState(() => _whatsapp = v)),
      SwitchListTile(contentPadding: EdgeInsets.zero, activeTrackColor: Brand.red, title: const Text('SMS'), value: _sms, onChanged: (v) => setState(() => _sms = v)),
      const SizedBox(height: 12),
      FilledButton(key: const Key('profile-save'), onPressed: _saving ? null : _save, child: Text(_saving ? l10n.saving : l10n.save)),
    ]);
  }
}
