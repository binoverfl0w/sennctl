#!/bin/sh
# Packs the programs in bin/ for a release: dist/PROGRAM-VERSION-linux-x86_64.tar.gz for each, and their checksums.
set -eu
cd "$(dirname "$0")/.."
version=$(sed -n 's/^ *version: "\(.*\)"$/\1/p' sennctl/package.blood)

pack() { # program, then the files that go beside it
    program=$1
    shift
    name=$program-$version-linux-x86_64
    mkdir -p "dist/$name/licenses/blood"
    cp "bin/$program" LICENSE "$@" "dist/$name/"
    # The programs contain parts of Blood's standard library and packages.
    for f in LICENSE THIRD-PARTY-NOTICES.md UNICODE-LICENSE.txt; do cp "$HOME/.blood/default/$f" "dist/$name/licenses/blood/"; done
    # The popup also contains wgpu-native.
    if [ "$program" = senn-popup ]; then cp -r .github/licenses/wgpu-native "dist/$name/licenses/"; fi
    tar -C dist --sort=name --owner=0 --group=0 --numeric-owner -czf "dist/$name.tar.gz" "$name"
    rm -r "dist/$name"
}

rm -rf dist
pack sennctl README.md protocol/PROTOCOL.md
pack senn-popup popup/README.md examples/*
(cd dist && sha256sum ./*.tar.gz > SHA256SUMS)
cat dist/SHA256SUMS
