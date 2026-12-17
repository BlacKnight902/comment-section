#!/usr/bin/env bash
# Export both release builds, then upload them to Steam with SteamPipe.
# Usage: steam/upload.sh <steam_build_account> [--preview]
#   --preview  runs the build without uploading, to check the file lists.
# Needs: GODOT (path to Godot 4.7.2, default "godot") with 4.7.2 export templates,
#        STEAMCMD (path to steamcmd.sh from the Steamworks SDK, default "steamcmd").
# The upload never sets the build live; do that in Steamworks (default branch).
set -euo pipefail

ACCOUNT="${1:?usage: steam/upload.sh <steam_build_account> [--preview]}"
PREVIEW="${2:-}"
GODOT="${GODOT:-godot}"
STEAMCMD="${STEAMCMD:-steamcmd}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$ROOT/steam/scripts/app_build.vdf"

if grep -q '"1000000"' "$SCRIPT"; then
	echo "Replace the placeholder app and depot IDs in steam/scripts/app_build.vdf first." >&2
	exit 1
fi

rm -rf "$ROOT/build/windows" "$ROOT/build/linux"
mkdir -p "$ROOT/build/windows" "$ROOT/build/linux"
"$GODOT" --headless --path "$ROOT" --export-release "Windows" "$ROOT/build/windows/CommentSection.exe"
"$GODOT" --headless --path "$ROOT" --export-release "Linux" "$ROOT/build/linux/CommentSection.x86_64"

if [ "$PREVIEW" = "--preview" ]; then
	BUILD_SCRIPT="$ROOT/steam/output/preview_app_build.vdf"
	mkdir -p "$ROOT/steam/output"
	# steam/output sits beside steam/scripts, so the copy's relative paths still work.
	sed 's/"Preview" "0"/"Preview" "1"/' "$SCRIPT" > "$BUILD_SCRIPT"
else
	BUILD_SCRIPT="$SCRIPT"
fi

# steamcmd asks for the password and Steam Guard code itself; nothing is stored here.
"$STEAMCMD" +login "$ACCOUNT" +run_app_build "$BUILD_SCRIPT" +quit
