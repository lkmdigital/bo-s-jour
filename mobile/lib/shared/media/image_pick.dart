import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Photo choisie par l'utilisateur, prête à être envoyée au serveur.
class PickedPhoto {
  const PickedPhoto({required this.bytes, required this.name});

  final List<int> bytes;
  final String name;
}

typedef PhotoPicker = Future<PickedPhoto?> Function({required bool camera});

/// Appareil photo ou photothèque. Redimensionnée (2000 px) et recompressée : le serveur n'accepte que JPEG/PNG et 5 Mo.
/// Remplaçable dans les tests.
final photoPickerProvider = Provider<PhotoPicker>((ref) => ({required bool camera}) async {
      final file = await ImagePicker().pickImage(source: camera ? ImageSource.camera : ImageSource.gallery, maxWidth: 2000, maxHeight: 2000, imageQuality: 85);
      if (file == null) return null;
      final lower = file.name.toLowerCase();
      final name = lower.endsWith('.png') || lower.endsWith('.jpg') || lower.endsWith('.jpeg') ? file.name : '${file.name.split('.').first}.jpg';

      return PickedPhoto(bytes: await file.readAsBytes(), name: name);
    });
