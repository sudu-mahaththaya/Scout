#!/usr/bin/env bash
# Easy update: re-download the latest Scout release.
set -euo pipefail
echo "Updating Scout..."
curl -fsSL https://raw.githubusercontent.com/sudu-mahaththaya/Scout/main/install.sh | bash
echo "Scout updated. Restart the app if it is running."
