#!/bin/bash
# Builds the pretended Spotify and `spot` for it in $W (needs git, cargo, openssl, ffmpeg). Takes a minute or two.
set -e
here=$(cd "$(dirname "$0")" && pwd); W=${W:-$here/../../out/fake}; mkdir -p "$W"; cd "$W"; W=$PWD
if [ ! -d patched ]; then
  git clone -q --filter=blob:none https://github.com/crmne/librespot patched
  git -C patched checkout -q 87687cb663a940ed6ae2974a2d8a4466ff7cdf6b
  git -C patched apply "$here/librespot.patch"
fi
mkdir -p patched/fake; cp -R "$here/src" "$here/Cargo.toml" "$here/Cargo.lock" patched/fake/
if [ ! -f patched/fake/n.bin ]; then
  openssl genrsa -out key.pem 2048 2>/dev/null
  openssl pkcs8 -topk8 -nocrypt -in key.pem -out patched/fake/key8.pem
  openssl rsa -in key.pem -modulus -noout | sed 's/Modulus=//' | xxd -r -p > patched/fake/n.bin
fi
(cd patched/fake && cargo build -q)
[ -f song.ogg ] || ffmpeg -v error -y -f lavfi -i "anoisesrc=d=61:c=pink:r=44100:a=0.3" -ac 2 -c:a vorbis -strict -2 -b:a 320k song.ogg
source "$here/../../env.sh"; cd "$here/../.."; blood build librespot.start.fake.main -o "$W/spotfake"
