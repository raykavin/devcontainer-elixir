#!/bin/sh
# Project identity and toolchain: project name, Elixir and Erlang/OTP versions,
# timezone and optional Phoenix support.
#
# Writes:
#   .devcontainer/.env.local          PROJECT_NAME, TZ
#   .devcontainer/devcontainer.json   container display name,
#                                     ELIXIR_INSTALL_PHOENIX and the Phoenix
#                                     extension line ("phoenix:extension")
#   .devcontainer/docker-compose.yml  container_name and the ELIXIR_OTP and TZ
#                                     build args
#
# Usage: make init-project   (needs .env.local: make init-env)
. "$(dirname "$0")/lib.sh"
require_env_file

# Tags of the official elixir image. Offering pairs rather than two questions
# rules out combinations that Elixir or ElixirLS does not support:
# https://hexdocs.pm/elixir/compatibility-and-deprecations.html
ELIXIR_OTP_KNOWN="1.20-otp-29 1.20-otp-28 1.20-otp-27 1.19-otp-28 1.19-otp-27"

section "Project"
CUR_TZ="$(env_get TZ)"
[ -n "$CUR_TZ" ] || CUR_TZ="$(compose_get TZ)"

PROJECT_NAME=$(ask_match "Project name" "$(env_get PROJECT_NAME)" \
  '^[A-Za-z0-9][A-Za-z0-9_.-]*$' "letters, digits, '.', '_' or '-'")
ELIXIR_OTP=$(ask_choice "Elixir and Erlang/OTP" "$ELIXIR_OTP_KNOWN" "$(compose_get ELIXIR_OTP)")
TIMEZONE=$(ask_match "Timezone" "$CUR_TZ" '^[A-Za-z0-9_+/-]+$' "e.g. America/Sao_Paulo")
PHOENIX=$(ask_yes_no "Install the Phoenix project generator?" "$(to_yn "$(json_get ELIXIR_INSTALL_PHOENIX)")")

log "Updating $ENV_FILE"
env_set PROJECT_NAME "$PROJECT_NAME"
env_set TZ           "$TIMEZONE"

log "Updating $DEVCONTAINER_JSON"
sed_inplace "$DEVCONTAINER_JSON" -e "s|\"name\": \"[^\"]*\"|\"name\": \"$PROJECT_NAME DevContainer (Elixir)\"|"
json_set ELIXIR_INSTALL_PHOENIX "$PHOENIX"
set_extension phoenixframework.phoenix "$PHOENIX"

log "Updating $COMPOSE_FILE"
sed_inplace "$COMPOSE_FILE" -e "s|container_name: .*|container_name: dev_$PROJECT_NAME|"
compose_set ELIXIR_OTP "$ELIXIR_OTP"
compose_set TZ         "$TIMEZONE"
