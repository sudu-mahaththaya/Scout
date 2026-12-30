#!/usr/bin/env bash
set -euo pipefail
REPO="sudu-mahaththaya/Scout"
ASSET="scout-linux-x64"
INSTALL_DIR="${HOME}/.local/bin"
mkdir -p "$INSTALL_DIR"
URL="https://github.com/${REPO}/releases/latest/download/${ASSET}"
echo "Downloading Scout..."
curl -fsSL "$URL" -o "$INSTALL_DIR/scout"
chmod +x "$INSTALL_DIR/scout"
echo "Installed to $INSTALL_DIR/scout"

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
