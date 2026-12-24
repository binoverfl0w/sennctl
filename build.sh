#!/bin/sh
# Builds the named programs into bin/: sennctl (when none is named), senn-popup, or both.
# With --install, also links them into ~/.local/bin.
set -eu
cd "$(dirname "$0")"
PATH="$HOME/.blood/bin:$PATH"

install=
programs=
for word in "$@"; do
    case $word in
        --install) install=1 ;;
        sennctl | senn-popup) programs="$programs $word" ;;
        *) echo "usage: ./build.sh [sennctl] [senn-popup] [--install]" >&2; exit 2 ;;
    esac
done

# The popup draws with wgpu-native; it is fetched once.
fetch_wgpu() {
    wgpu=pkg/ui/linux/third_party/wgpu
    [ ! -f "$wgpu/lib/libwgpu_native.a" ] || return 0
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    curl -fsSL -o "$tmp/wgpu.zip" \
        https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-x86_64-release.zip
    echo "95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a  $tmp/wgpu.zip" | sha256sum -c --quiet
    mkdir -p "$wgpu/lib"
    unzip -qo "$tmp/wgpu.zip" 'include/*' lib/libwgpu_native.a -d "$wgpu"
}

mkdir -p bin
for program in ${programs:-sennctl}; do
    case $program in
        sennctl) entry=sennctl.main ;;
        senn-popup) entry=popup.main; fetch_wgpu ;;
    esac
    # Built aside and moved in, so a running copy is not disturbed.
    blood build "$entry" -o "bin/.$program.new"
    mv -f "bin/.$program.new" "bin/$program"
    if [ -n "$install" ]; then
        mkdir -p "$HOME/.local/bin"
        ln -sfn "$PWD/bin/$program" "$HOME/.local/bin/$program"
        echo "linked ~/.local/bin/$program"
    fi
done
