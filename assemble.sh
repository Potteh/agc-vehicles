#!/bin/sh
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d ./build.XXXXXX)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/stream"
for f in agcsup.yft agcsup_hi.yft; do
    cat ".parts/$f.00" ".parts/$f.01" > "$tmp/stream/$f"
done
cp stream/agcsup.ytd "$tmp/stream/"
(cd "$tmp" && sha256sum -c ../SHA256SUMS)
mv "$tmp"/stream/*.yft stream/
sha256sum -c SHA256SUMS
echo 'agcsup files verified. See README.md for Qbox setup.'
