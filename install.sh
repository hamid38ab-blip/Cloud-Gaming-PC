

#!/usr/bin/env bash
set -Eeuo pipefail

LOG_FILE="${HOME}/cloud-gaming-install.log"

exec > >(tee -a "$LOG_FILE") 2>&1

trap 'echo "❌ Error on line $LINENO. Check: $LOG_FILE"' ERR

echo "=================================="
echo "🎮 Cloud Gaming PC - Installer V2"
echo "=================================="

# Check operating system
if [[ ! -f /etc/os-release ]]; then
    echo "❌ Cannot identify operating system."
    exit 1
fi

source /etc/os-release

if [[ "$ID" != "ubuntu" && "$ID" != "debian" && \
      "${ID_LIKE:-}" != *"debian"* ]]; then
    echo "❌ Ubuntu/Debian required."
    exit 1
fi

# Check package manager
if ! command -v apt-get >/dev/null 2>&1; then
    echo "❌ apt-get not found."
    exit 1
fi

# Root permissions
if [[ "$EUID" -eq 0 ]]; then
    SUDO=""
elif command -v sudo >/dev/null 2>&1; then
    SUDO="sudo"
else
    echo "❌ sudo is required."
    exit 1
fi

echo ""
echo "📦 Updating packages..."
$SUDO apt-get update -y

echo ""
echo "🖥️ Installing XFCE desktop..."

$SUDO DEBIAN_FRONTEND=noninteractive apt-get install -y \
    xfce4 \
    xfce4-terminal \
    xfce4-goodies \
    dbus-x11 \
    x11-xserver-utils \
    xauth \
    curl \
    wget \
    git \
    mesa-utils \
    pulseaudio-utils \
    alsa-utils \
    unzip \
    jq \
    python3 \
    python3-pip \
    ca-certificates

echo ""
echo "🎮 Checking GPU..."

if command -v nvidia-smi >/dev/null 2>&1; then
    nvidia-smi
else
    echo "⚠️ NVIDIA GPU unavailable."
    echo "The session may be using CPU or another GPU."
fi

echo ""
echo "🔊 Checking audio..."

if command -v pactl >/dev/null 2>&1; then
    pactl info || echo "⚠️ Audio server not running."
else
    echo "⚠️ PulseAudio tools unavailable."
fi

echo ""
echo "🖥️ Checking desktop..."

if command -v startxfce4 >/dev/null 2>&1; then
    echo "✅ XFCE installed."
else
    echo "❌ XFCE installation incomplete."
    exit 1
fi

echo ""
echo "=================================="
echo "✅ Cloud Gaming PC V2 Base Ready"
echo "📄 Log: $LOG_FILE"
echo "=================================="
