#!/usr/bin/env bash
# Packages: the terminal screensaver, and ttfx, which draws its effects.
#
# ttfx has no binaries or Homebrew formula, so it is built from the commit pinned
# by TTFX_REF in scripts/common with cargo (install Rust with `brew install rust`
# or rustup; without cargo this step installs only the command and says so).
# The text it animates is .config/screensaver/text.txt, copied by 70-configs.
set -euo pipefail
# shellcheck source=scripts/common
source "$(dirname "$0")/../common"

pretty_print "${green}Installing screensaver${neutral}"
mkdir -p "$HOME/.local/bin"
cp local/bin/screensaver "$HOME/.local/bin/screensaver"

state="$HOME/.local/state/screensaver/ttfx-ref"
if [ -x "$HOME/.local/bin/ttfx" ] && [ "$(cat "$state" 2>/dev/null)" = "$TTFX_REF" ]; then
  pretty_print "${yellow}ttfx ${TTFX_REF:0:12} already installed, skipping ...${neutral}"
elif ! command -v cargo >/dev/null; then
  pretty_print "${yellow}cargo not found, skipping ttfx (brew install rust, then ./install.sh screensaver) ...${neutral}"
else
  pretty_print "${green}Building ttfx ${TTFX_REF:0:12}${neutral}"
  cargo install --git "$TTFX_REPO" --rev "$TTFX_REF" --root "$HOME/.local" --force ttfx
  mkdir -p "$(dirname "$state")"
  echo "$TTFX_REF" >"$state"
fi
