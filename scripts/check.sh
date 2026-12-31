#!/usr/bin/env bash
# Check the template, then add it to a scratch project, check that, and take
# it out again, with the tools fetch-tools.sh downloaded.
set -euo pipefail

tools="${TOOLS:-.tools}"
template="${TEMPLATE:-template}"
hv="$tools/bin/happyview"
plugins=()
for dir in "$tools"/plugins/*/; do
  plugins+=(--plugin "$dir")
done
id=$(sed -nE 's/^id = "([^"]+)"/\1/p' "$template/template.toml")

echo "== check $id"
"$hv" template check "$template" "${plugins[@]}"

echo "== pack $id and check the package"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
cp -R "$template" "$scratch/template"
archive=$(TEMPLATE="$scratch/template" DIST="$scratch/dist" scripts/pack.sh 0.0.0)
"$hv" template check "$archive" "${plugins[@]}"

echo "== add $id to a scratch project"
project="$scratch/project"
mkdir -p "$project/src"
: > "$project/happyview.toml"
"$hv" template add "$project" "$template"
"$hv" check "$project" "${plugins[@]}"

echo "== remove $id"
lexicons=()
while IFS= read -r path; do
  lexicons+=(--remove "${path#"$template/"}")
done < <(find "$template/src/lexicons" -name '*.json' | sort)
"$hv" template remove "$project" "$id" "${lexicons[@]}"
if [ -n "$(find "$project/src" -type f)" ]; then
  echo "files left behind after removing $id:" >&2
  find "$project/src" -type f >&2
  exit 1
fi
"$hv" check "$project" "${plugins[@]}"
