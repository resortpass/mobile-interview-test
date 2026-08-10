#!/bin/bash
#
# Regenerates ResortPass.xcodeproj from project.yml.
#
# Use this rather than calling xcodegen directly: XcodeGen can only put local packages in one
# navigator group, and the second step splits the app's own features out from the layers they are
# built from.

set -euo pipefail
cd "$(dirname "$0")"

# Renaming or deleting a source file leaves SwiftPM's per-package build state pointing at inputs
# that no longer exist, and the next build fails with "couldn't build ... missing inputs" until it
# is discarded. Cheap to clear, and it makes regeneration reliable after a layout change.
find . -name .build -maxdepth 4 -type d -not -path "./.git/*" -exec rm -rf {} +

xcodegen generate
python3 Scripts/group-features.py
