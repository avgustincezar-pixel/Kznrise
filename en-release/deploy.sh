#!/usr/bin/env bash
# Runs on the web server from inside the copied en-release folder.
# Adds English subtitles to the talk on the English main page.
set -euo pipefail
SITE=/home/dima/site/kznrise
BACKUP="/home/dima/site/kznrise.backups/before-en-subtitles-$(date +%Y-%m-%d-%H%M%S)"
HERE="$(cd "$(dirname "$0")" && pwd)"

(cd "$HERE/files" && sha256sum -c --quiet ../new.sha256)
# Stop if anyone edited the live page after this release was built.
(cd "$SITE" && sha256sum -c --quiet "$HERE/baseline.sha256") || { echo "LIVE FILES CHANGED, nothing published"; exit 1; }

mkdir -p "$BACKUP/en"
cp "$SITE/en/index.html" "$BACKUP/en/"
# Subtitles first, so the page never points to a missing file.
cp "$HERE/files/media/lecture-1-en.vtt" "$SITE/media/"
cp "$HERE/files/en/index.html" "$SITE/en/"
(cd "$SITE" && sha256sum -c --quiet "$HERE/new.sha256")
echo "PUBLISHED, backup: $BACKUP"
