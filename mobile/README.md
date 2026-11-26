# boséjour — application mobile (Flutter)

Application iOS et Android de boséjour (voyageur, puis partenaire). Elle consomme la même API que le site
(`https://api.bosejour.ci/api`). Conception complète : [`docs/mobile/CONCEPTION-APPLI-FLUTTER.md`](../docs/mobile/CONCEPTION-APPLI-FLUTTER.md).

## Lancer l'appli

```bash
cd mobile
flutter pub get
flutter run                                   # contre l'API de production
flutter run --dart-define=API_URL=http://10.0.2.2:8000/api   # émulateur Android vers l'API locale (php artisan serve)
flutter run --dart-define=API_URL=http://127.0.0.1:8000/api  # simulateur iOS vers l'API locale
```

## Vérifier

```bash
flutter analyze          # analyse du code (doit rester à zéro remarque)
flutter test             # tests
flutter test --tags screenshots --run-skipped --update-goldens test/screenshots   # captures d'écran de contrôle (test/screenshots/out/)
flutter gen-l10n         # après avoir modifié lib/l10n/*.arb (les fichiers générés sont commités)
```

## Organisation

| Dossier | Rôle |
|---|---|
| `lib/core/` | Configuration, thème de marque, réseau (Dio, jeton, erreurs), stockage sécurisé, navigation |
| `lib/features/<fonction>/` | `data/` (appels API), `domain/` (modèles), `presentation/` (écrans et widgets) |
| `lib/l10n/` | Textes français et anglais (`app_fr.arb`, `app_en.arb`) |
| `assets/` | Polices DM Sans, Baloo 2, Dancing Script et logos de la marque |
| `test/` | Tests (réseau simulé, aucun accès internet) |

## Principes

- **Aucune règle métier dans l'appli** : prix, disponibilités, garantie, commission viennent de l'API.
- **Jeton d'accès** dans le Keychain (iOS) / Keystore (Android), jamais en clair ; un jeton refusé (401) ferme la session.
- **Erreurs** : les messages du serveur adressés au voyageur sont repris, les pannes techniques ne montrent jamais de détail.
- Identifiant d'application : `ci.bosejour.app`.

## État (2026-11-26)

**Voyageur** : recherche avec filtres, fiche, réservation (avec ou sans compte), paiement MaliaPay, mes réservations et annulation, inscription / code
e-mail / double authentification, assistant Bo, profil, pièce d'identité, programme Membre et parrainage (QR, ambassadeur),
paiements et avoirs, favoris, messages, avis, notifications (liste), aide, retrouver une réservation, suppression de compte.

**Partenaire** (mêmes onglets, selon le rôle) : tableau de bord, demandes à accepter ou refuser, réservations, arrivée par code,
calendrier (ouvrir, fermer, prix), établissements, avis et réponses, revenus et reversements, messages.
La création et la modification détaillée d'un établissement, les documents et les collaborateurs restent sur le site.

**Pas encore fait** : notifications push (compte OneSignal + clé Apple), liens profonds (identifiant d'équipe Apple et empreinte
de signature Android), carte, signature Android et publication (comptes Apple et Google), essai sur Android et sur de vrais appareils.

**Sans compte** : le jeton de la réservation, remis une seule fois par le serveur, est gardé dans le stockage sécurisé du téléphone
(`guest_bookings.dart`) ; il permet de la suivre, la payer et l'annuler tant qu'elle n'est pas payée.

**Publication** : équipe Apple LKM DIGITAL SARL (`XXHXGKAXKT`), iPhone seulement.

**Prérequis serveur** : `DELETE /api/me`, `GET /api/app/config`. La version minimale se règle avec le paramètre
`mobile_min_version` (table `settings`) ; en dessous, l'appli demande une mise à jour.
