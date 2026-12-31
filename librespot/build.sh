#!/bin/bash
# Builds out/spot and signs it, always in the same way: the Keychain lets a program read the sign-in without asking when it
# meets the requirement it was allowed under. See app/bloodify/build.sh.
set -e
cd "$(dirname "$0")/.."; source env.sh; id=com.awesamarth.blood-music.spot
blood build librespot.start.main -o out/spot
if security find-identity -p codesigning | grep -q '"Bloodify Local"'; then codesign --force --sign "Bloodify Local" --identifier $id out/spot
else codesign --force --sign - --identifier $id -r="designated => identifier \"$id\"" out/spot; fi
codesign --verify --strict out/spot && codesign -d -r- out/spot 2>&1 | tail -1
