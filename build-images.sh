#!/bin/sh
set -eu
for project in Api GoogleHealth Projection; do
  name=$(echo "$project" | tr '[:upper:]' '[:lower:]')
  docker build -f src/Dockerfile --build-arg PROJECT="$project" -t "${PREFIX:-hanois}/$name:${TAG:-dev}" .
done
docker build -f apps/web/Dockerfile -t "${PREFIX:-hanois}/web:${TAG:-dev}" .
