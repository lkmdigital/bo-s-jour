import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/media/image_pick.dart';
import '../../../shared/widgets/page.dart';

/// Adresse complète d'un média renvoyé en chemin relatif (« /storage/… »).
String mediaUrl(String value) => value.startsWith('http') ? value : '${AppConfig.apiOrigin}${value.startsWith('/') ? '' : '/'}$value';

/// Demande « appareil photo ou photothèque », puis rend la photo choisie (null si on renonce).
Future<PickedPhoto?> pickPhoto(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final camera = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(key: const Key('photo-camera'), leading: const Icon(Icons.photo_camera_outlined), title: Text(l10n.photoCamera), onTap: () => Navigator.pop(sheet, true)),
        ListTile(key: const Key('photo-gallery'), leading: const Icon(Icons.photo_library_outlined), title: Text(l10n.photoGallery), onTap: () => Navigator.pop(sheet, false)),
      ]),
    ),
  );
  if (camera == null) return null;
  try {
    return await ref.read(photoPickerProvider)(camera: camera);
  } catch (_) {
    if (context.mounted) showMessage(context, l10n.photoDenied);

    return null;
  }
}
