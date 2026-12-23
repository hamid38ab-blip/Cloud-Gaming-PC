
#!/usr/bin/env bash
set -Eeuo pipefail

echo "=================================="
echo " CLOUD GAMING PC - COLAB ENGINE"
echo "=================================="

LOG="$HOME/colab-engine.log"
exec > >(tee -a "$LOG") 2>&1

echo "[1/5] Checking Ubuntu..."
cat /etc/os-release

if ! command -v apt-get >/dev/null 2>&1; then
    echo "ERROR: Ubuntu/Debian required"
    exit 1
fi

echo "[2/5] Checking GPU..."
if command -v nvidia-smi >/dev/null 2>&1; then
    nvidia-smi
else
    echo "WARNING: NVIDIA GPU unavailable"
fi

echo "[3/5] Checking RAM..."
free -h

echo "[4/5] Checking disk..."
df -h /

echo "[5/5] Installing desktop..."

if [ "$EUID" -eq 0 ]; then
    SUDO=""
else
    SUDO="sudo"
fi

$SUDO apt-get update -y

$SUDO DEBIAN_FRONTEND=noninteractive apt-get install -y \
    xfce4 \
    xfce4-terminal \
    dbus-x11 \
    mesa-utils \
    curl \
    wget \
    git \
    unzip \
    jq \
    python3 \
    python3-pip

echo "=================================="
echo " COLAB ENGINE READY"
echo "=================================="

echo "GPU:"
if command -v nvidia-smi >/dev/null 2>&1; then
    nvidia-smi
else
    echo "No NVIDIA GPU detected"
fi

echo "Log saved to: $LOG"
