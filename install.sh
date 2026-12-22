
#!/usr/bin/env bash
set -euo pipefail

echo "🎮 Cloud Gaming PC Setup"
echo "Checking system..."

if ! command -v apt-get >/dev/null 2>&1; then
  echo "This script requires Ubuntu/Debian."
  exit 1
fi

echo "📦 Updating packages..."
sudo apt-get update -y

echo "🖥️ Installing desktop tools..."
sudo apt-get install -y \
  xfce4 \
  xfce4-terminal \
  dbus-x11 \
  x11-xserver-utils \
  curl \
  wget \
  git \
  mesa-utils

echo "🎮 Checking GPU..."
if command -v nvidia-smi >/dev/null 2>&1; then
  nvidia-smi
else
  echo "No NVIDIA GPU detected."
fi

echo "✅ Basic desktop environment installed."
