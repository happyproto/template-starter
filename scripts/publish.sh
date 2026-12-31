#!/usr/bin/env bash
# Publish the template to the registry under the account in HPY_CREDENTIAL.
# The release workflow runs it after semantic-release has written the version
# into template.toml.
set -euo pipefail

: "${VERSION:?}"
: "${TRACK:?}"
: "${HPY_CREDENTIAL:?add an HPY_CREDENTIAL repository secret; see the README}"
template="${TEMPLATE:-template}"

if ! hpy registry template --help > /dev/null 2>&1; then
  echo "::warning::this hpy can't publish templates yet; the release and its package are on GitHub, but nothing was sent to the registry"
  exit 0
fi

hpy registry template publish -C "$template" \
  --version "$VERSION" --track "$TRACK" \
  --no-input --yes --json
