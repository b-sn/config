#!/usr/bin/env bash

# Source: https://github.com/keepassxreboot/keepassxc/wiki/Building-KeePassXC

latest=$(basename "$(curl -fsSL -o /dev/null -w '%{url_effective}' 'https://github.com/keepassxreboot/keepassxc/releases/latest')")
current=

if command -v keepassxc >/dev/null 2>&1; then
  output=$(keepassxc --version)
  current="${output##* }"
fi

if printf '%s\n' "$latest" "$current" | sort -V -C; then
  echo "KeepAssXC already the latest version"
  exit 0
fi

START_DIR="$PWD"
MAKE_DIR="$(mktemp -d)"

sudo apt install -y build-essential cmake g++ asciidoctor
sudo apt install -y qt6-base-dev qt6-svg-dev qt6-tools-dev libusb-1.0-0-dev libbotan-3-dev zlib1g-dev libminizip-dev libpcsclite-dev libkeyutils-dev libxi-dev libxtst-dev libqrencode-dev
sudo apt install -y qtbase5-dev libqt5svg5-dev qttools5-dev libqt5x11extras5-dev libargon2-dev qtbase5-private-dev
git clone \
    --depth 1 \
    --branch "$latest" \
    https://github.com/keepassxreboot/keepassxc.git \
    "$MAKE_DIR/keepassxc"

cmake \
    -S "$MAKE_DIR/keepassxc" \
    -B "$MAKE_DIR/build" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/usr/local \
    -DWITH_TESTS=OFF \
    -DWITH_ASAN=OFF \
    -DKPXC_FEATURE_NETWORK=OFF \
    -DKPXC_FEATURE_BROWSER=ON \
    -DKPXC_FEATURE_SSHAGENT=ON

cmake --build "$BUILD_DIR/build" --parallel "$(nproc)"
sudo cmake --install "$BUILD_DIR/build"

cd "$START_DIR"
rm -fR "$MAKE_DIR"
