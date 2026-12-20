#!/bin/sh
# Builds dist/gestao-salao-server.tar.gz: the server and the migration tool
# compiled for x64 and arm64 Linux, the migrations and the setup files.
# No secrets inside. Runs on this computer, from any folder.
set -eu

SERVER_FOLDER=$(cd "$(dirname "$0")/.." && pwd)
STAGING_FOLDER="$SERVER_FOLDER/build/deploy/gestao-salao-server"
BUNDLE_FILE="$SERVER_FOLDER/dist/gestao-salao-server.tar.gz"

rm -rf "$STAGING_FOLDER"
mkdir -p "$STAGING_FOLDER" "$(dirname "$BUNDLE_FILE")"

cd "$SERVER_FOLDER"
dart pub get >/dev/null

for TARGET_ARCH in x64 arm64; do
  mkdir -p "$STAGING_FOLDER/bin/$TARGET_ARCH"
  for PROGRAM in server migrate; do
    dart compile exe --target-os linux --target-arch "$TARGET_ARCH" \
      "bin/$PROGRAM.dart" -o "$STAGING_FOLDER/bin/$TARGET_ARCH/$PROGRAM" >/dev/null
  done
done

cp -r migrations "$STAGING_FOLDER/migrations"
cp deploy/setup.sh deploy/gestao-salao-server.service deploy/production.env "$STAGING_FOLDER/"

tar czf "$BUNDLE_FILE" -C "$(dirname "$STAGING_FOLDER")" gestao-salao-server
echo "$BUNDLE_FILE"
