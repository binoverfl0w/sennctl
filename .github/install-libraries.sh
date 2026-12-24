#!/bin/sh
# Installs what building the popup needs, on Ubuntu 24.04.
set -eu
sudo=$(command -v sudo || true)
$sudo apt-get update -q
$sudo apt-get install -qy --no-install-recommends clang-19 curl unzip ca-certificates pkg-config libwayland-dev \
    libxcb1-dev libxcb-randr0-dev libxkbcommon-dev libfreetype-dev libharfbuzz-dev libfontconfig-dev
