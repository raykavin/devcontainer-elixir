#!/bin/sh
# Builds the production image. Needs Docker, i.e. runs on the host.
#
# Usage: ./build.sh image-name version elixir-otp-tag   (or: make build)
# Set RELEASE_NAME when mix.exs configures more than one release.
set -eu

if [ "$#" -ne 3 ]; then
  echo "Usage: $0 <image-name> <version> <elixir-otp-tag, e.g. 1.20-otp-29>" >&2
  exit 1
fi

cd "$(dirname "$0")/../.."
echo "Building Docker image: $1:$2 (Elixir $3)"
docker build -f Dockerfile \
  --build-arg ELIXIR_OTP="$3" \
  --build-arg RELEASE_NAME="${RELEASE_NAME:-}" \
  -t "$1:$2" .
