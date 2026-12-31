#!/bin/sh
# Hex, rebar3, the optional Phoenix generator and the project's dependencies
# (runs inside the container). Elixir and Erlang/OTP come with the image;
# ElixirLS comes with its VS Code extension; Credo, Dialyxir and Sobelow are
# development dependencies of the Mix project (make new adds them).
#
# Run by `make setup`; safe to re-run:  make setup-elixir
# Installed archives are kept. To update them, run `mix local.hex`,
# `mix local.rebar` or `mix local.phx`.
set -e

log()  { echo "> $*"; }
info() { echo "  $*"; }

cd "$(dirname "$0")/../.."

log "Elixir toolchain"
elixir --version | sed -n 's/^\(Erlang\|Elixir\)/  \1/p'

log "Installing Hex and rebar3"
mix local.hex --force --if-missing
mix local.rebar --force --if-missing

if [ "$ELIXIR_INSTALL_PHOENIX" = true ]; then
  if ls -d "$MIX_HOME"/archives/phx_new-* > /dev/null 2>&1; then
    info "Phoenix generator already installed, skipping"
  else
    log "Installing the Phoenix project generator (phx_new)"
    mix archive.install hex phx_new --force
  fi
fi

if [ -f mix.exs ]; then
  log "Fetching dependencies"
  mix deps.get
else
  info "No mix.exs yet. Create the project with: make new"
fi
