import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Chaque page du site ouverte par l'appli doit exister dans le site de ce dépôt. Trois liens menaient à une erreur 404
/// (conditions d'utilisation, confidentialité, aide) : un magasin d'applications refuse une politique de confidentialité introuvable.
void main() {
  test('les liens de l\'appli vers le site mènent à des pages qui existent', () {
    final site = Directory('../frontend/app');
    final call = RegExp(r"(?:sitePage|open)\('(/[a-z0-9/_-]+)'\)");
    final links = <String>{
      for (final file in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart')))
        for (final match in call.allMatches(file.readAsStringSync())) match.group(1)!,
    };

    expect(links, containsAll(['/cgu', '/confidentialite', '/faq']));
    for (final link in links) {
      expect(File('${site.path}$link/page.tsx').existsSync(), isTrue, reason: 'aucune page « $link » sur le site');
    }
  }, skip: Directory('../frontend/app').existsSync() ? false : 'dossier du site absent');
}
