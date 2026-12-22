#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="$HOME/.local/share/voice-dictation"
BIN_DIR="$HOME/.local/bin"

echo "=== Offline Voice Dictation Installer ==="

# 1. Detect session type (Wayland vs X11)
SESSION_TYPE="${XDG_SESSION_TYPE:-x11}"
echo "[1/4] 偵測到桌面環境: $SESSION_TYPE"

# 2. Install system dependencies if needed
if command -v apt-get >/dev/null 2>&1; then
  echo "[2/4] 偵測到 Debian/Ubuntu/Linux Mint (apt)"
  PKGS="python3-venv python3-pip libnotify-bin"
  if [ "$SESSION_TYPE" = "wayland" ]; then
    PKGS="$PKGS wl-clipboard wtype"
  else
    PKGS="$PKGS xclip xdotool"
  fi
  if ! command -v pw-record >/dev/null 2>&1 && ! command -v arecord >/dev/null 2>&1; then
    PKGS="$PKGS alsa-utils"
  fi
  echo "即將安裝系統套件: $PKGS"
  sudo apt-get update -qq
  sudo apt-get install -y $PKGS
elif command -v pacman >/dev/null 2>&1; then
  echo "[2/4] 偵測到 Arch/CachyOS (pacman)"
  PKGS="python libnotify"
  if [ "$SESSION_TYPE" = "wayland" ]; then
    PKGS="$PKGS wl-clipboard wtype"
  else
    PKGS="$PKGS xclip xdotool"
  fi
  echo "即將安裝系統套件: $PKGS"
  sudo pacman -S --needed --noconfirm $PKGS
else
  echo "[2/4] 未偵測到 apt 或 pacman，請手動確認已安裝 python3, venv, 剪貼簿與錄音工具。"
fi

# 3. Create Python venv and install faster-whisper + opencc
echo "[3/4] 建立 Python 虛擬環境並安裝 faster-whisper 與 OpenCC..."
mkdir -p "$INSTALL_DIR" "$BIN_DIR"
python3 -m venv "$INSTALL_DIR/venv"
"$INSTALL_DIR/venv/bin/pip" install --quiet --upgrade pip
"$INSTALL_DIR/venv/bin/pip" install --quiet faster-whisper opencc-python-reimplemented

# Detect NVIDIA GPU
if command -v nvidia-smi >/dev/null 2>&1 && nvidia-smi >/dev/null 2>&1; then
  echo "偵測到 NVIDIA GPU，安裝 CUDA 12 加速函式庫 (cublas / cudnn)..."
  "$INSTALL_DIR/venv/bin/pip" install --quiet nvidia-cublas-cu12 nvidia-cudnn-cu12
else
  echo "未偵測到作用中的 NVIDIA GPU，將自動使用 CPU (small int8) 模式。"
fi

# 4. Copy scripts
echo "[4/4] 安裝執行腳本..."
cp "$SCRIPT_DIR/transcribe.py" "$INSTALL_DIR/transcribe.py"
cp "$SCRIPT_DIR/voice-dictate" "$BIN_DIR/voice-dictate"
chmod +x "$INSTALL_DIR/transcribe.py" "$BIN_DIR/voice-dictate"

echo ""
echo "=== 安裝完成！ ==="
echo "請在系統設定的「鍵盤快捷鍵」新增自訂指令："
echo "  指令: $BIN_DIR/voice-dictate"
echo "按第一下開始錄音，按第二下停止並辨識（自動複製並貼上）。"
