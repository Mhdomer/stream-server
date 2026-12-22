#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_BIN="${HOME}/.local/bin"
mkdir -p "$TARGET_BIN"

for script in media-ingest media-queue media-clean tv-audio eject-hdd stremio-addon-install; do
  chmod +x "${REPO_DIR}/bin/${script}"
  ln -sf "${REPO_DIR}/bin/${script}" "${TARGET_BIN}/${script}"
  echo "Linked ${TARGET_BIN}/${script} -> ${REPO_DIR}/bin/${script}"
done

echo "Done. Optional root install for Plex subtitle wrapper: sudo install -m 0755 ${REPO_DIR}/bin/install-plex-sub-wrapper /usr/local/bin/install-plex-sub-wrapper"
