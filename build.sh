#!/bin/sh
# Builds ./sennctl. With --install, also links it into ~/.local/bin.
set -eu
cd "$(dirname "$0")"
PATH="$HOME/.blood/bin:$PATH"

blood pkg fetch
# Built aside and moved in, so a running copy is not disturbed.
blood build sennctl.main -o .sennctl.new && mv -f .sennctl.new sennctl

if [ "${1:-}" = --install ]; then
    mkdir -p "$HOME/.local/bin"
    ln -sfn "$PWD/sennctl" "$HOME/.local/bin/sennctl"
    echo "linked ~/.local/bin/sennctl"
fi
