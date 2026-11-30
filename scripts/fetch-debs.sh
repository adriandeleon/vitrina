#!/usr/bin/env bash
# Downloads the .deb files from the latest release of every repository in an apps list.
#
# Usage: fetch-debs.sh <apps.txt> <out-dir>
#
# Fails if a repository's latest release has no .deb, so a broken release never makes an app
# disappear from the published repository: the previous deployment stays up instead. A repository
# with no published release at all (an app added before its first release) is skipped with a
# warning, since there's nothing to lose yet; failing to ask GitHub still fails the build.
set -euo pipefail

apps=$1
out=$2
mkdir -p "$out"

grep -vE '^\s*(#|$)' "$apps" | while read -r repo; do
  published=$(gh release list --repo "$repo" --exclude-drafts --exclude-pre-releases --limit 1 \
    --json tagName -q '.[].tagName')
  if [ -z "$published" ]; then
    echo "::warning title=No release yet::$repo has no published release; skipping it"
    continue
  fi
  tag=$(gh release view --repo "$repo" --json tagName -q .tagName)
  echo "$repo $tag"
  gh release download "$tag" --repo "$repo" --pattern '*.deb' --dir "$out" --clobber
done
