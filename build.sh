#!/bin/bash

DOCKER_BUILDKIT=1 docker build \
  --build-arg RELEASE_TAG="v0.4.2" \
  --build-arg CARGO_BUILD_JOBS=1 \
  --build-arg CARGO_PROFILE_LTO=off \
  --build-arg CARGO_PROFILE_CODEGEN_UNITS=4 \
  --build-arg CARGO_PROFILE_STRIP=symbols \
  -t sail:latest .