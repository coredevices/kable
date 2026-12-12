#!/bin/sh
# Publishes kable-core (Android + iOS) to our R2 Maven repo.
#   R2_BUCKET=<bucket> scripts/publish-r2.sh <version>
# Needs an rclone remote named "r2" (RCLONE_CONFIG_R2_* env vars or rclone config).
set -eu
VERSION="$1"
BUCKET="${R2_BUCKET:?set R2_BUCKET}"
REPO=build/r2-repo

cd "$(dirname "$0")/.."
rm -rf "$REPO"
# Keep the existing version lists, so this publish adds to them.
rclone copy "r2:$BUCKET" "$REPO" --include "io/github/coredevices/kable/**/maven-metadata.xml*"
./gradlew :kable-core:publishKotlinMultiplatformPublicationToR2Repository \
          :kable-core:publishAndroidPublicationToR2Repository \
          :kable-core:publishIosArm64PublicationToR2Repository \
          :kable-core:publishIosSimulatorArm64PublicationToR2Repository \
          -PVERSION_NAME="$VERSION" -PRELEASE_SIGNING_ENABLED=false
rclone copy "$REPO" "r2:$BUCKET"
