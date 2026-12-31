#!/usr/bin/env bash
# Publish the packed release to the registry under the account in
# HPY_CREDENTIAL. The release workflow runs it after semantic-release.
set -euo pipefail

: "${VERSION:?}"
: "${TRACK:?}"
: "${HPY_CREDENTIAL:?add an HPY_CREDENTIAL repository secret; see the README}"
id=$(sed -nE 's/^id = "([^"]+)"/\1/p' "${TEMPLATE:-template}/template.toml")
archive="${DIST:-dist}/$id-$VERSION.tar.gz"
[ -f "$archive" ] || { echo "::error::$archive is missing; scripts/pack.sh makes it"; exit 1; }

if ! hpy registry template --help > /dev/null 2>&1; then
  echo "::warning::this hpy can't publish templates yet; the release and its package are on GitHub, but nothing was sent to the registry"
  exit 0
fi

hpy registry template publish "$archive" \
  --version "$VERSION" --track "$TRACK" \
  --no-input --yes --json --wait
