#!/usr/bin/env bash
# Stamp the release version into template.toml and pack the template as
# dist/<id>-<version>.tar.gz, the file a URL install or the registry takes.
set -euo pipefail

version="${1:?usage: scripts/pack.sh <version>}"
template="${TEMPLATE:-template}"
manifest="$template/template.toml"

sed -E -i.bak "s/^version = \"[^\"]*\"/version = \"$version\"/" "$manifest"
rm "$manifest.bak"
id=$(sed -nE 's/^id = "([^"]+)"/\1/p' "$manifest")

cp LICENSE "$template/LICENSE"
trap 'rm -f "$template/LICENSE"' EXIT
dist="${DIST:-dist}"
mkdir -p "$dist"
archive="$dist/$id-$version.tar.gz"
entries=()
for entry in template.toml happyview.toml README.md LICENSE src; do
  [ -e "$template/$entry" ] && entries+=("$entry")
done
COPYFILE_DISABLE=1 tar -czf "$archive" -C "$template" --exclude .DS_Store "${entries[@]}"
echo "$archive"
