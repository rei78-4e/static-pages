#!/usr/bin/env bash
# Build and install niri from source on Debian.
# Usage: curl -fsSL <URL> | bash
#   NIRI_REF=v25.11 curl -fsSL <URL> | bash   # pin a tag (default: latest release tag)
set -euo pipefail

SRC_DIR="${NIRI_SRC_DIR:-$HOME/.local/src/niri}"
PREFIX="/usr/local"

echo "==> Installing build dependencies"
sudo apt-get update
sudo apt-get install -y git curl gcc clang pkg-config \
  libudev-dev libgbm-dev libxkbcommon-dev libegl1-mesa-dev libwayland-dev \
  libinput-dev libdbus-1-dev libsystemd-dev libseat-dev libpipewire-0.3-dev \
  libpango1.0-dev libdisplay-info-dev

if ! command -v cargo >/dev/null 2>&1; then
  echo "==> Installing Rust via rustup"
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal
fi
# shellcheck disable=SC1091
. "$HOME/.cargo/env"
rustup update stable

echo "==> Fetching niri source"
if [ -d "$SRC_DIR/.git" ]; then
  git -C "$SRC_DIR" fetch --tags --force
else
  mkdir -p "$(dirname "$SRC_DIR")"
  git clone https://github.com/niri-wm/niri "$SRC_DIR"
fi
cd "$SRC_DIR"
REF="${NIRI_REF:-$(git tag --sort=-v:refname | grep -E '^v[0-9]' | head -n1)}"
echo "==> Checking out $REF"
git checkout --quiet "$REF"

echo "==> Building (this takes a while)"
cargo build --release   # never --all-features

echo "==> Installing files"
sudo install -Dm755 target/release/niri          "$PREFIX/bin/niri"
sudo install -Dm755 resources/niri-session       "$PREFIX/bin/niri-session"
sudo install -Dm644 resources/niri.desktop       "$PREFIX/share/wayland-sessions/niri.desktop"
sudo install -Dm644 resources/niri-portals.conf  "$PREFIX/share/xdg-desktop-portal/niri-portals.conf"
sudo install -Dm644 resources/niri.service       /etc/systemd/user/niri.service
sudo install -Dm644 resources/niri-shutdown.target /etc/systemd/user/niri-shutdown.target
[ -f resources/rs.bxt.niri.desktop ] && sudo install -Dm644 resources/rs.bxt.niri.desktop "$PREFIX/share/applications/rs.bxt.niri.desktop"
[ -f resources/niri.png ] && sudo install -Dm644 resources/niri.png "$PREFIX/share/icons/hicolor/256x256/apps/niri.png"
[ -f resources/niri.svg ] && sudo install -Dm644 resources/niri.svg "$PREFIX/share/icons/hicolor/scalable/apps/niri.svg"

# niri.service points at /usr/bin/niri by default
sudo sed -i "s#/usr/bin/niri#$PREFIX/bin/niri#g" /etc/systemd/user/niri.service
systemctl --user daemon-reload 2>/dev/null || true

echo "==> Done: $($PREFIX/bin/niri --version)"
echo "Pick 'niri' at your login screen, or run 'niri-session' from a TTY."
