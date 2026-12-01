#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

if command -v flatpak-builder >/dev/null 2>&1; then
  BUILDER=(flatpak-builder)
else
  BUILDER=(flatpak run --user org.flatpak.Builder)
fi

"${BUILDER[@]}" \
  --user --install-deps-from=flathub --assumeyes \
  --force-clean --disable-rofiles-fuse --repo=repo --install \
  "$@" builddir com.t3tools.t3code.yml
