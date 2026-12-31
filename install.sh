#!/usr/bin/env bash
set -euo pipefail
REPO="sudu-mahaththaya/Scout"
ASSET="scout-linux-x64"
INSTALL_DIR="${HOME}/.local/bin"
LIB_DIR="${HOME}/.local/lib"
mkdir -p "$INSTALL_DIR" "$LIB_DIR"
URL="https://github.com/${REPO}/releases/latest/download/${ASSET}"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT
echo "Downloading Scout..."
# Download to a temp file, then move it into place. Writing over a running
# binary fails with ETXTBSY; a move replaces the path without touching it.
curl -fsSL "$URL" -o "$TMP_DIR/scout"
chmod +x "$TMP_DIR/scout"
mv -f "$TMP_DIR/scout" "$INSTALL_DIR/scout"
echo "Installed to $INSTALL_DIR/scout"

# Scout needs libwgpu_native.so (wgpu-native v29, the version Blood links).
# Install it only when it is missing, so existing setups are not touched.
if [ ! -e "$LIB_DIR/libwgpu_native.so" ]; then
  WGPU_VERSION="v29.0.1.1"
  WGPU_ZIP_URL="https://github.com/gfx-rs/wgpu-native/releases/download/${WGPU_VERSION}/wgpu-linux-x86_64-release.zip"
  echo "Downloading libwgpu_native.so (wgpu-native ${WGPU_VERSION})..."
  curl -fsSL "$WGPU_ZIP_URL" -o "$TMP_DIR/wgpu.zip"
  if command -v unzip >/dev/null 2>&1; then
    unzip -q -o "$TMP_DIR/wgpu.zip" "lib/libwgpu_native.so" -d "$TMP_DIR"
  elif command -v python3 >/dev/null 2>&1; then
    python3 - "$TMP_DIR/wgpu.zip" "$TMP_DIR" <<'PY'
import sys, zipfile
with zipfile.ZipFile(sys.argv[1]) as z:
    z.extract("lib/libwgpu_native.so", sys.argv[2])
PY
  else
    echo "Error: need unzip or python3 to unpack wgpu-native." >&2
    exit 1
  fi
  install -m 755 "$TMP_DIR/lib/libwgpu_native.so" "$LIB_DIR/libwgpu_native.so.tmp"
  mv -f "$LIB_DIR/libwgpu_native.so.tmp" "$LIB_DIR/libwgpu_native.so"
  echo "Installed $LIB_DIR/libwgpu_native.so"
fi

# Install icon and desktop entry
ICON_DIR="$HOME/.local/share/icons"
APP_DIR="$HOME/.local/share/applications"
mkdir -p "$ICON_DIR" "$APP_DIR"
curl -fsSL "https://raw.githubusercontent.com/sudu-mahaththaya/Scout/main/docs/img/logo.jpg" -o "$ICON_DIR/scout.jpg" 2>/dev/null || true
cat > "$APP_DIR/scout.desktop" <<EOF
[Desktop Entry]
Name=Scout
Exec=$INSTALL_DIR/scout
Icon=$ICON_DIR/scout.jpg
Type=Application
Terminal=false
Categories=Network;
EOF
case ":$PATH:" in
  *":$INSTALL_DIR:"*) ;;
  *)
    for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
      if [ -f "$rc" ] && ! grep -q "$INSTALL_DIR" "$rc"; then
        printf '\nexport PATH="%s:$PATH"\n' "$INSTALL_DIR" >> "$rc"
      fi
    done
    export PATH="$INSTALL_DIR:$PATH"
    echo "Added $INSTALL_DIR to PATH. Restart your shell or run: export PATH=\"$INSTALL_DIR:\$PATH\""
    ;;
esac
