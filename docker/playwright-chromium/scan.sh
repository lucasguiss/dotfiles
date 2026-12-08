#!/usr/bin/env bash
# Scan playwright-chromium for HIGH/CRITICAL CVEs with Trivy (pinned by digest).
# The image is exported to a tar and mounted read-only: Trivy never gets the Docker socket.
set -euo pipefail

IMAGE="${1:-playwright-chromium:latest}"
TRIVY="aquasec/trivy@sha256:6c905f47039ccead7e05e9c452b9a880e02d5a410d7eb6b70fa71fd9f7f54a36"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

docker save -o "$tmp/image.tar" "$IMAGE"
chmod 644 "$tmp/image.tar"
docker run --rm -v "$tmp/image.tar:/in/image.tar:ro" "$TRIVY" \
  image --quiet --input /in/image.tar --scanners vuln --severity HIGH,CRITICAL "${@:2}"
