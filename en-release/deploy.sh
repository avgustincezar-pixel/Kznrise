#!/usr/bin/env bash
# Runs on the web server from inside the copied en-release folder.
# Publishes the English version in /en/ and adds the language switch to the Ukrainian pages.
set -euo pipefail
SITE=/home/dima/site/kznrise
BACKUP="/home/dima/site/kznrise.backups/before-en-$(date +%Y-%m-%d-%H%M%S)"
HERE="$(cd "$(dirname "$0")" && pwd)"

(cd "$HERE/files" && sha256sum -c --quiet ../new.sha256)
# Stop if anyone edited the live pages after this release was built.
(cd "$SITE" && sha256sum -c --quiet "$HERE/baseline.sha256") || { echo "LIVE FILES CHANGED, nothing published"; exit 1; }

mkdir -p "$BACKUP"
(cd "$SITE" && cut -c67- "$HERE/baseline.sha256" | xargs cp --parents -t "$BACKUP")
if [ -d "$SITE/en" ]; then cp -a "$SITE/en" "$BACKUP/en"; fi

# English pages first, so the switch never points to a missing page.
mkdir -p "$SITE/en"
cp -r "$HERE/files/en/." "$SITE/en/"
(cd "$HERE/files" && find . -type f -not -path './en/*' -exec cp --parents -t "$SITE" {} +)
(cd "$SITE" && sha256sum -c --quiet "$HERE/new.sha256")
echo "PUBLISHED, backup: $BACKUP"
