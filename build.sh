#!/bin/bash
# Compila e instala o Cafezinho.app. Precisa das Command Line Tools: xcode-select --install
set -euo pipefail
cd "$(dirname "$0")"

APP="Cafezinho.app"

# Redesenha o ícone só se ele não existir ou se o desenho mudou.
if [ ! -f AppIcon.icns ] || [ icone.swift -nt AppIcon.icns ]; then
  swift icone.swift
fi

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp AppIcon.icns "$APP/Contents/Resources/"

swiftc -O Cafezinho.swift \
  -o "$APP/Contents/MacOS/Cafezinho" \
  -framework Cocoa -framework IOKit

cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>Cafezinho</string>
  <key>CFBundleDisplayName</key><string>Cafezinho</string>
  <key>CFBundleIdentifier</key><string>local.cafezinho</string>
  <key>CFBundleExecutable</key><string>Cafezinho</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>11.0</string>
  <key>LSUIElement</key><true/>
</dict>
</plist>
EOF

codesign --force --sign - "$APP"

# Instala em /Applications, substituindo a versão antiga.
# Só chega aqui se a compilação deu certo (set -e).
DEST="/Applications/$APP"

pkill -x Cafezinho || true # não é erro se ele já estiver fechado
for _ in {1..20}; do
  pgrep -x Cafezinho > /dev/null || break
  sleep 0.25
done
if pgrep -x Cafezinho > /dev/null; then
  echo "O Cafezinho não fechou. Feche pelo menu e rode de novo." >&2
  exit 1
fi

rm -rf "$DEST"
mv "$APP" "$DEST"
open "$DEST"

echo "Pronto: instalado em $DEST"
