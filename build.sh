#!/bin/sh
# Builds ./senn-popup. With --install, also links it into ~/.local/bin.
set -eu
cd "$(dirname "$0")"
PATH="$HOME/.blood/bin:$PATH"

wgpu=pkg/ui/linux/third_party/wgpu
if [ ! -f "$wgpu/lib/libwgpu_native.a" ]; then
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    curl -fsSL -o "$tmp/wgpu.zip" \
        https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-x86_64-release.zip
    echo "95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a  $tmp/wgpu.zip" | sha256sum -c --quiet
    mkdir -p "$wgpu/lib"
    unzip -qo "$tmp/wgpu.zip" 'include/*' lib/libwgpu_native.a -d "$wgpu"
fi

# Built aside and moved in, so a running copy is not disturbed.
blood build senn.main -o .senn-popup.new && mv -f .senn-popup.new senn-popup

if [ "${1:-}" = --install ]; then
    mkdir -p "$HOME/.local/bin"
    ln -sfn "$PWD/senn-popup" "$HOME/.local/bin/senn-popup"
    echo "linked ~/.local/bin/senn-popup"
fi
