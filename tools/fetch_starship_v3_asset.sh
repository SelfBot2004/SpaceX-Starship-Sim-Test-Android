#!/usr/bin/env bash
set -euo pipefail

# Source asset: "SpaceX Starship Block 3" by Clarence365, CC BY 4.0.
# The haskaomni/blueprint project provides a processed 8 MB GLB and analysis.
# This script fetches it at build time and creates a mobile-optimised derivative.
SOURCE_URL="https://raw.githubusercontent.com/haskaomni/blueprint/main/public/models/starship-block3.glb"
SOURCE_GIT_BLOB_SHA1="5f35c951b6e79e6a061addadf82d00628c4cb00a"
SOURCE="/tmp/starship-block3-source.glb"
OUTPUT="godot/assets/starship-block3-mobile.glb"

mkdir -p godot/assets
curl --fail --location --retry 3 --retry-delay 2 "$SOURCE_URL" --output "$SOURCE"
ACTUAL_GIT_BLOB_SHA1=$(git hash-object "$SOURCE")
test "$ACTUAL_GIT_BLOB_SHA1" = "$SOURCE_GIT_BLOB_SHA1"
npm install --global @gltf-transform/cli@4.5.1

# Keep semantic node hierarchy for separate ship, flap and Raptor assemblies.
# Do not apply meshopt/Draco compression: the Godot Android importer must be
# able to load the asset without a runtime decoder.
gltf-transform optimize "$SOURCE" /tmp/starship-block3-optimized.glb \
  --simplify true \
  --simplify-ratio 0.28 \
  --simplify-error 0.01 \
  --texture-size 1024 \
  --texture-compress webp \
  --no-compress \
  --no-instance \
  --no-flatten \
  --no-join

# Godot 4.4 does not import KHR_mesh_quantization. Restore core glTF float
# attributes after the optimization pass while retaining simplified geometry.
gltf-transform dequantize /tmp/starship-block3-optimized.glb "$OUTPUT"

test -s "$OUTPUT"
sha256sum "$OUTPUT"
ls -lh "$OUTPUT"
