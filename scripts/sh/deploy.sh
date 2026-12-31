#!/bin/sh
# Pushes the production image. Needs Docker, i.e. runs on the host.
#
# Usage: ./deploy.sh image-name version   (or: make deploy)
set -eu

if [ "$#" -ne 2 ]; then
  echo "Usage: $0 <image-name> <version>" >&2
  exit 1
fi

echo "Pushing Docker image: $1:$2"
docker push "$1:$2"
