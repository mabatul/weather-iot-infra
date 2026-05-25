#!/usr/bin/env bash
# usage: ./scripts/push-image.sh <service> <tag>
# example: ./scripts/push-image.sh weather-producer latest

set -e

SERVICE=${1:?usage: push-image.sh <service> <tag>}
TAG=${2:-latest}
REGISTRY=${REGISTRY:-localhost:5000}

echo "building $SERVICE..."
docker build -t "$REGISTRY/$SERVICE:$TAG" "../$SERVICE"

echo "pushing to local registry..."
docker push "$REGISTRY/$SERVICE:$TAG"

echo "done: $REGISTRY/$SERVICE:$TAG"
