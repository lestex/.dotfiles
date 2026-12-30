#!/usr/bin/env bash
# Packages: desktop apps.
set -euo pipefail
# shellcheck source=scripts/common
source "$(dirname "$0")/../common"
require_brew

# Comment out what you don't want.
apps=(
  google-chrome
  bitwarden
  rectangle
  hiddenbar
  vlc
  # slack
  telegram
  codex # OpenAI's coding agent, a terminal app
)
brew_casks ${apps[@]+"${apps[@]}"}
