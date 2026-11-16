#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 guanzi008
# SPDX-License-Identifier: LGPL-3.0-or-later
set -euo pipefail

root=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
revision=$(git -C "$root" rev-parse HEAD)
output=${OUTPUT_DIR:-"$root/artifacts/openkylin"}
if ! git -C "$root" diff --quiet HEAD --; then
  echo 'Commit tracked source changes before building a published package.' >&2
  exit 1
fi
mkdir -p "$output"
output=$(realpath "$output")
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
git -C "$stage" init -q
git -C "$stage" fetch -q --depth=1 "$root" "$revision"
git -C "$stage" checkout -q --detach FETCH_HEAD

docker run --rm \
  --mount "type=bind,source=$stage,target=/src,readonly" \
  --mount "type=bind,source=$output,target=/output" \
  --env DEBIAN_FRONTEND=noninteractive \
  --env "BUILD_JOBS=${BUILD_JOBS:-8}" \
  --env "OUTPUT_UID=$(id -u)" --env "OUTPUT_GID=$(id -g)" \
  "${IMAGE:-openkylin/openkylin:3.0}" bash -eu -o pipefail -c '
        mkdir -p /build/linyaps-box
        cp -a /src/. /build/linyaps-box/
        cd /build/linyaps-box
        apt-get update
        apt-get install -y --no-install-recommends build-essential dpkg-dev git
        git config --global --add safe.directory /build/linyaps-box
        apt-get build-dep -y .
        dpkg-buildpackage -b -us -uc -j"$BUILD_JOBS"
        cp /build/linglong-box*.deb /build/linglong-box*.buildinfo /build/linglong-box*.changes /output/
        cd /output
        sha256sum ./*.deb > SHA256SUMS
        chown "$OUTPUT_UID:$OUTPUT_GID" ./*.deb ./*.buildinfo ./*.changes SHA256SUMS
    '
