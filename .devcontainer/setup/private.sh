#!/bin/sh
# Access to private dependencies (runs inside the container). Each part skips
# itself when its variables in .devcontainer/.env.local are not set:
#   GIT_PRIVATE_HOST + GIT_CONFIG_TOKEN        Git dependencies over HTTPS
#   HEX_ORGANIZATION + HEX_ORGANIZATION_KEY    packages of a Hex organization
# Credentials are written only to the container's Git and Hex configuration,
# never to the repository.
#
# Hex exchanges the organization key for a token that lasts about 25 minutes.
# Run this step again before fetching new private packages, or sign in once
# with `mix hex.user auth`.
#
# Run by `make setup`; safe to re-run:  make setup-private
set -e

log()  { echo "> $*"; }
info() { echo "  $*"; }

if [ -n "$GIT_PRIVATE_HOST" ] && [ -n "$GIT_CONFIG_TOKEN" ]; then
  log "Configuring Git access to $GIT_PRIVATE_HOST"
  # Drop entries of a previous token before adding the current one
  git config --global --get-regexp '^url\..*\.insteadof$' 2> /dev/null \
    | while read -r key value; do
        [ "$value" = "https://$GIT_PRIVATE_HOST/" ] || continue
        git config --global --unset-all "$key"
      done
  git config --global \
    url."https://${GIT_CONFIG_DEV_USERNAME:-git}:$GIT_CONFIG_TOKEN@$GIT_PRIVATE_HOST/".insteadOf \
    "https://$GIT_PRIVATE_HOST/"
  info "Git credentials configured"
else
  info "GIT_PRIVATE_HOST / GIT_CONFIG_TOKEN not set, skipping private Git access"
fi

if [ -n "$HEX_ORGANIZATION" ] && [ -n "$HEX_ORGANIZATION_KEY" ]; then
  log "Authorizing the Hex organization $HEX_ORGANIZATION"
  mix local.hex --force --if-missing
  mix hex.organization auth "$HEX_ORGANIZATION" --key "$HEX_ORGANIZATION_KEY"
else
  info "HEX_ORGANIZATION / HEX_ORGANIZATION_KEY not set, skipping Hex organization"
fi
