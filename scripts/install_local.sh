#!/bin/bash
# Compile Bento en Release, la signe avec le certificat stable « Bento
# Signing » et l'installe dans /Applications, puis la relance.
#
#   ./scripts/install_local.sh
#
# Pourquoi : macOS lie les autorisations (Accessibilité, Calendrier,
# Automatisation…) à la SIGNATURE de l'app. Une build ad hoc change de signature à
# chaque compilation et macOS redemande tout. Signée par ce script, Bento
# garde la même identité d'une version à l'autre : les accès tiennent.
#
# Le certificat vit dans un trousseau à part
# (~/Library/Keychains/bento-signing.keychain-db), dont le mot de passe est
# rangé dans ~/Library/Application Support/BentoSigning/keychain-password
# (lisible par toi seule). Ainsi la signature ne demande jamais le mot de
# passe de session. Voir docs/SIGNING.md.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KEYCHAIN="$HOME/Library/Keychains/bento-signing.keychain-db"
PASSWORD_FILE="$HOME/Library/Application Support/BentoSigning/keychain-password"
IDENTITY="Bento Signing"
BUILD_DIR="$ROOT/build/local"
APP_NAME="Bento.app"
DEST="/Applications/$APP_NAME"

[ -f "$KEYCHAIN" ] || { echo "error: trousseau de signature introuvable ($KEYCHAIN). Voir docs/SIGNING.md." >&2; exit 1; }
[ -f "$PASSWORD_FILE" ] || { echo "error: mot de passe du trousseau introuvable ($PASSWORD_FILE)." >&2; exit 1; }

security unlock-keychain -p "$(cat "$PASSWORD_FILE")" "$KEYCHAIN"
HASH="$(security find-certificate -c "$IDENTITY" -Z "$KEYCHAIN" | awk '/SHA-1/ { print $3 }')"
[ -n "$HASH" ] || { echo "error: certificat « $IDENTITY » absent du trousseau." >&2; exit 1; }

cd "$ROOT"
echo "→ Génération du projet"
xcodegen generate --quiet

echo "→ Compilation Release"
xcodebuild -project Bento.xcodeproj -scheme Bento -configuration Release \
  -destination 'platform=macOS' -derivedDataPath "$BUILD_DIR" \
  CODE_SIGN_IDENTITY="-" CODE_SIGN_STYLE=Manual ENABLE_HARDENED_RUNTIME=NO build -quiet

BUILT="$BUILD_DIR/Build/Products/Release/$APP_NAME"
[ -d "$BUILT" ] || { echo "error: $BUILT introuvable après la compilation." >&2; exit 1; }

echo "→ Signature avec « $IDENTITY »"
# Sans « hardened runtime », comme la release (release.yml) : sans les
# entitlements qui vont avec, il bloquerait l'automatisation (bouton
# « Redémarrer » du Moniteur). Il ne sert qu'à la notarisation.
codesign --force --deep --timestamp=none \
  --keychain "$KEYCHAIN" --sign "$HASH" "$BUILT"
codesign --verify --strict "$BUILT"

echo "→ Installation dans /Applications"
pkill -x Bento 2>/dev/null || true
sleep 1
if [ -d "$DEST" ]; then
  # À la corbeille plutôt qu'effacée : récupérable en cas de souci.
  mv "$DEST" "$HOME/.Trash/Bento-$(date +%Y%m%d-%H%M%S).app"
fi
ditto "$BUILT" "$DEST"

echo "→ Lancement"
open "$DEST"
echo "✓ Bento installée et signée avec « $IDENTITY »."
