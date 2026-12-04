# Fiche Google Play — boséjour 1.0.0

## Création de l'application
- Nom : boséjour
- Langue par défaut : français (fr-FR)
- Application (pas un jeu), gratuite
- Identifiant du paquet (fixé par le premier envoi) : ci.bosejour.app
- Compte : LKM DIGITAL (organisation)

## Fiche principale

### Description courte (80 max)
Hôtels, résidences et lodges en Côte d'Ivoire : comparez, réservez, payez.

### Description complète (4000 max)
Reprendre la description de `../app-store/fiche-app-store.md`.

### Éléments graphiques (dossier de ce fichier)
- Icône : `icone-512.png`
- Image de présentation : `banniere-1024x500.jpg`
- Captures téléphone : `01-accueil.jpg` à `05-bo.jpg` (1314 × 2336, format 9:16)

### Paramètres
- Catégorie : Voyages et infos locales
- E-mail de contact : support@bosejour.ci
- Site web : https://bosejour.ci
- Politique de confidentialité : https://bosejour.ci/confidentialite

## Contenu de l'application
- Annonces : non
- Accès à l'application : une partie est réservée aux comptes. Fournir les comptes de démonstration remis à Apple (même mot de passe) et préciser que la recherche et la réservation fonctionnent sans compte.
- Public cible : 18 ans et plus
- Application d'actualités, de santé, gouvernementale, financière : non
- Questionnaire de classification (IARC) : les utilisateurs échangent des messages et publient des avis ; signalement et blocage disponibles ; pas de partage de position ; pas de jeux d'argent ; les achats portent sur des séjours réels, hors achats intégrés.
- Assistant IA : Bo génère du texte ; l'accord est demandé avant la première question.

## Sécurité des données
- Collecte : oui. Partage : les données de réservation vont à l'établissement choisi à la demande de l'utilisateur ; les messages à Bo sont traités par un prestataire (Anthropic) pour le compte de boséjour.
- Chiffrement en transit : oui (HTTPS).
- Suppression : possible depuis l'application et sur https://bosejour.ci/supprimer-mon-compte
- Toutes les données ci-dessous : collectées, liées au compte, finalité « Fonctionnement de l'application » (et « Gestion du compte » pour les coordonnées). Aucune publicité ni suivi.

| Catégorie Google | Type | Obligatoire ? |
|---|---|---|
| Informations personnelles | Nom, adresse e-mail, numéro de téléphone | oui |
| Informations personnelles | ID utilisateur | oui |
| Informations personnelles | Adresse (ville et pays de résidence) | non |
| Informations personnelles | Autres informations (pièce d'identité, société) | non |
| Informations financières | Historique des achats | oui |
| Photos et vidéos | Photos (profil, pièce d'identité) | non |
| Messages | Autres messages dans l'application | non |
| Activité dans les applications | Autres contenus générés par l'utilisateur (avis, questions à Bo) | non |

## Publication
- Envoyer `build/app/outputs/bundle/release/app-release.aab` (signé avec la clé d'envoi).
- Accepter la signature d'application par Google Play.
- Production, pays : tous (comme sur iOS).
