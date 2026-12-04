#!/bin/bash
# Crée la clé d'envoi Google Play de boséjour et mobile/android/key.properties. Le mot de passe n'est ni affiché ni envoyé.
set -euo pipefail
cd "$(dirname "$0")/.."
DIR="$HOME/Documents/cles-bosejour"
KEY="$DIR/bosejour-upload.jks"
PROPS="mobile/android/key.properties"
[ -e "$KEY" ] && { echo "La clé existe déjà : $KEY (je ne l'écrase pas)."; exit 1; }
read -rs -p "Mot de passe de la clé (12 caractères minimum, lettres et chiffres) : " P1; echo
read -rs -p "Retapez-le : " P2; echo
[ "$P1" = "$P2" ] || { echo "Les deux saisies sont différentes."; exit 1; }
[ "${#P1}" -ge 12 ] || { echo "Il faut au moins 12 caractères."; exit 1; }
[[ "$P1" =~ ^[A-Za-z0-9._@%+=-]+$ ]] || { echo "Utilisez seulement lettres, chiffres et . _ @ % + = -"; exit 1; }
mkdir -p "$DIR"; chmod 700 "$DIR"
STOREPASS="$P1" keytool -genkeypair -keystore "$KEY" -storetype PKCS12 -alias upload -keyalg RSA -keysize 2048 -validity 10000 \
  -dname "CN=boséjour, O=LKM DIGITAL SARL, C=CI" -storepass:env STOREPASS -keypass:env STOREPASS
( umask 077; printf 'storeFile=%s\nstorePassword=%s\nkeyPassword=%s\nkeyAlias=upload\n' "$KEY" "$P1" "$P1" > "$PROPS" )
chmod 600 "$KEY"
echo
echo "Clé créée : $KEY"
echo "Sauvegardez ce fichier ET le mot de passe hors de ce Mac (gestionnaire de mots de passe) : ils servent à chaque mise à jour."
