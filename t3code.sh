#!/bin/bash

# Flatpak delivers updates; electron-updater cannot write to /app.
export T3CODE_DISABLE_AUTO_UPDATE=1

# T3 Code reads PATH from `$SHELL -ilc`. The host login shell (zsh, fish) is
# usually missing from the runtime, so fall back to the runtime's bash, which
# still reads ~/.bash_profile and ~/.bashrc from the shared home directory.
if [ ! -x "${SHELL:-}" ]; then
    export SHELL=/bin/bash
fi

# Default location of the Claude Code native installer and many other CLIs.
export PATH="${HOME}/.local/bin:${PATH}"

FLAGS=()
if [ -f "${XDG_CONFIG_HOME}/t3code-flags.conf" ]; then
    mapfile -t FLAGS < <(grep -Ev '^\s*($|#)' "${XDG_CONFIG_HOME}/t3code-flags.conf")
fi

exec zypak-wrapper /app/t3code/t3code "${FLAGS[@]}" "$@"
