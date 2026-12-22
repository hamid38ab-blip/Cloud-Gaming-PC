
#!/usr/bin/env bash
set -euo pipefail

echo "🎮 Installing Steam..."

sudo dpkg --add-architecture i386
sudo apt-get update -y

sudo apt-get install -y \
  software-properties-common \
  steam-installer

echo "✅ Steam installation step completed."
echo "Open Steam from the desktop and sign in."
