#!/bin/sh
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d ./build.XXXXXX)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/stream"
for f in CyberTruckV.yft CyberTruckV_hi.yft; do
    cat ".parts/$f.00" ".parts/$f.01" > "$tmp/stream/$f"
done
cp stream/CyberTruckV.ytd "$tmp/stream/"
(cd "$tmp" && sha256sum -c ../SHA256SUMS)
mv "$tmp"/stream/*.yft stream/
sha256sum -c SHA256SUMS
echo 'CyberTruckV files verified. See README.txt for Qbox setup.'
