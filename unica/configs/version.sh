# Copyright (c) 2025 Salvo Giangreco
# SPDX-License-Identifier: GPL-3.0-or-later

# Only the below variable(s) need to be changed!
VERSION_MAJOR=3
VERSION_MINOR=2
VERSION_PATCH=1

# The below variables will be generated automatically
#
# Version name
ROM_VERSION="${VERSION_MAJOR}.${VERSION_MINOR}.${VERSION_PATCH}"
# Append "+" to version name if commits have been added since the last tag
LATEST_TAG="$(git describe --tags --abbrev=0 2> /dev/null)"
if [ "$LATEST_TAG" ]; then
    if [[ "$(git rev-list --count "$LATEST_TAG...HEAD" 2> /dev/null)" =~ 0*[1-9][0-9]* ]]; then
        ROM_VERSION+="+"
    fi
fi
# Append current commit hash to version name
# XqFeng: on the build VM the sourced tree is synced from the Mac and its git HEAD is
# stale, so prefer the commit recorded by sync_src_to_vm.sh in .sync_stamp.
SYNC_STAMP_FILE="${SRC_DIR:-$(pwd)}/.sync_stamp"
SYNC_COMMIT="$(grep -m1 -oE '@[0-9a-f]{7,40}' "$SYNC_STAMP_FILE" 2> /dev/null | tr -d '@')"
ROM_VERSION+="-${SYNC_COMMIT:-$(git rev-parse --short HEAD 2> /dev/null || echo "null")}"
# Append "-dirty" to version name if uncommitted changes are detected
if [ "$(git --no-optional-locks status -uno --porcelain 2> /dev/null)" ]; then
    ROM_VERSION+="-dirty"
fi
