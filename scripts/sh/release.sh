#!/bin/sh
# Assembles a production release with `mix release`. Used by make release and by
# the Dockerfile. Extra arguments go to mix release (e.g. --path /release).
#
# RELEASE_NAME selects one of several releases configured in mix.exs. An
# umbrella project must configure its releases there:
# https://hexdocs.pm/mix/Mix.Tasks.Release.html
set -eu
cd "$(dirname "$0")/../.."
export MIX_ENV=prod

mix deps.get --only prod
mix compile

# Digest and minify the assets of Phoenix applications that define the alias
for dir in . apps/*; do
  grep -qs '"assets.deploy":' "$dir/mix.exs" || continue
  echo "> mix assets.deploy ($dir)"
  (cd "$dir" && mix assets.deploy)
done

mix release ${RELEASE_NAME:+"$RELEASE_NAME"} --overwrite "$@"
