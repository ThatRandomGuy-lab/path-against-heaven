#!/usr/bin/env bash
# Build the events without the companions, which are not reviewed yet (project/ink/events/companions.ink).
cd "$(dirname "$0")/../.." || exit 1
T=$(mktemp -d); cp project/ink/events/*.ink "$T/"; rm -f "$T/companions.ink"; INK_DIR=$T node tools/inkc/ink_build.js; r=$?; rm -r "$T"; exit $r
