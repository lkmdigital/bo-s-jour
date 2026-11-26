import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error_text.dart';
import '../../../core/theme/brand.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/media/image_pick.dart';
import '../../../shared/widgets/page.dart';
import '../../auth/presentation/auth_scaffold.dart';
import '../data/account_repository.dart';
import '../domain/account_models.dart';
import 'photo_source.dart';

/// Pièce d'identité du voyageur : type, numéro, photos recto (et verso pour la CNI et le permis).
class IdentityScreen extends ConsumerStatefulWidget {
  const IdentityScreen({super.key});

  @override
  ConsumerState<IdentityScreen> createState() => _IdentityScreenState();
}

class _IdentityScreenState extends ConsumerState<IdentityScreen> {
  String _type = 'CNI';
  final _number = TextEditingController();
  PickedPhoto? _recto;
  PickedPhoto? _verso;
  bool _busy = false;
  bool _replace = false;
  String? _error;

  bool get _twoSides => _type != 'Passeport';

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    if (_number.text.trim().isEmpty || _recto == null || (_twoSides && _verso == null)) {
      setState(() => _error = l10n.identityIncomplete);

      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(accountRepositoryProvider).uploadIdentity(type: _type, number: _number.text.trim(), recto: _recto!, verso: _twoSides ? _verso : null);
      ref.invalidate(identityProvider);
      if (mounted) {
        setState(() => _replace = false);
        showMessage(context, l10n.identitySent);
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _slot(String key, String label, PickedPhoto? photo, ValueChanged<PickedPhoto> onPicked) {
    final l10n = AppLocalizations.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        key: Key(key),
        leading: Icon(photo == null ? Icons.add_a_photo_outlined : Icons.check_circle_rounded, color: photo == null ? Brand.grayGreen : const Color(0xFF16A34A)),
        title: Text(label),
        subtitle: Text(photo == null ? l10n.identityAddPhoto : photo.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        onTap: () async {
          final picked = await pickPhoto(context, ref);
          if (picked != null) setState(() => onPicked(picked));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = ref.watch(identityProvider);

    return AppPage(
      title: l10n.identityTitle,
      children: asyncChildren<IdentityStatus>(context, status, onRetry: () => ref.invalidate(identityProvider), builder: (s) {
        if (s.submitted && !_replace) {
          return [
            EmptyState(
              icon: s.verified ? Icons.verified_rounded : Icons.hourglass_top_rounded,
              message: '${s.type ?? ''} ${s.number ?? ''}\n\n${s.verified ? l10n.identityVerified : l10n.identityPending}',
              action: OutlinedButton(key: const Key('identity-replace'), onPressed: () => setState(() => _replace = true), child: Text(l10n.identityReplace)),
            ),
          ];
        }

        return [
          Text(l10n.identityIntro, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          if (_error != null) AuthErrorBanner(_error!),
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: [
              const ButtonSegment(value: 'CNI', label: Text('CNI')),
              ButtonSegment(value: 'Passeport', label: Text(l10n.identityPassport)),
              ButtonSegment(value: 'Permis', label: Text(l10n.identityLicence)),
            ],
            selected: {_type},
            onSelectionChanged: (v) => setState(() => _type = v.first),
          ),
          const SizedBox(height: 16),
          FieldLabel(l10n.identityNumber),
          TextField(key: const Key('identity-number'), controller: _number, textCapitalization: TextCapitalization.characters),
          const SizedBox(height: 16),
          _slot('identity-recto', _twoSides ? l10n.identityFront : l10n.identityPage, _recto, (p) => _recto = p),
          if (_twoSides) _slot('identity-verso', l10n.identityBack, _verso, (p) => _verso = p),
          const SizedBox(height: 10),
          FilledButton(key: const Key('identity-send'), onPressed: _busy ? null : _send, child: Text(_busy ? l10n.saving : l10n.identitySend)),
        ];
      }),
    );
  }
}
