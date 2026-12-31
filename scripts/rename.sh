#!/usr/bin/env bash
# Move the example from com.example.notes and the id example-notes to your
# own namespace and template id.
set -euo pipefail

namespace="${1:?usage: scripts/rename.sh <namespace> <template id>, e.g. com.alice.notes alice-notes}"
id="${2:?usage: scripts/rename.sh <namespace> <template id>}"
template="${TEMPLATE:-template}"

[[ "$namespace" =~ ^[a-z][a-z0-9-]*(\.[a-z][a-z0-9-]*)+$ ]] || { echo "'$namespace' is not a namespace like com.alice.notes" >&2; exit 2; }
[[ "$id" =~ ^[a-z0-9-]{1,64}$ ]] || { echo "'$id' is not a template id: 1-64 of a-z, 0-9, and -" >&2; exit 2; }

old_dir="$template/src/lexicons/com/example/notes"
new_dir="$template/src/lexicons/${namespace//.//}"
[ -d "$old_dir" ] || { echo "$old_dir is gone; the template was already renamed" >&2; exit 1; }

mkdir -p "$(dirname "$new_dir")"
mv "$old_dir" "$new_dir"
rmdir -p "$template/src/lexicons/com/example" 2>/dev/null || true
mv "$template/src/lib/templates/example-notes" "$template/src/lib/templates/$id"

depth=$(tr -cd . <<< "$namespace" | wc -c | tr -d ' ')
up=$(printf '../%.0s' $(seq 1 $((depth + 2))))
grep -rlE 'com\.example\.notes|example-notes' "$template" | while IFS= read -r file; do
  sed -E -i.bak \
    -e "s/com\.example\.notes/$namespace/g" \
    -e "s#(\.\./)+lib/templates/example-notes/#${up}lib/templates/$id/#g" \
    -e "s/example-notes/$id/g" \
    "$file"
  rm "$file.bak"
done

echo "renamed to $namespace and $id; set name in $template/template.toml next"
