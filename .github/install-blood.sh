#!/bin/sh
# Installs the Blood compiler this project is built with into ~/.blood, for machines without one.
set -eu
version=0.0.23
sha256=22bc7b4896607dfc0d69dab91db54416b94367b81646e77d12054f682866ec9a

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL --retry 3 -o "$tmp/blood.tar.gz" \
    "https://github.com/anomalyco/blood/releases/download/v$version/blood-$version-linux-x86_64.tar.gz"
echo "$sha256  $tmp/blood.tar.gz" | sha256sum -c --quiet
mkdir -p "$HOME/.blood/toolchains/v$version" "$HOME/.blood/bin"
tar -xzf "$tmp/blood.tar.gz" -C "$HOME/.blood/toolchains/v$version"
ln -sfn "toolchains/v$version" "$HOME/.blood/default"
ln -sfn ../default/blood "$HOME/.blood/bin/blood"
"$HOME/.blood/bin/blood" --version
