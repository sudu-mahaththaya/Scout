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
echo "Make sure $INSTALL_DIR is in your PATH."
