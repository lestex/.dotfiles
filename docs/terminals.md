# Terminals and tmux

Ghostty and Alacritty start tmux. kitty runs your login shell and uses its own tabs.

## Shared defaults

All three are kept the same; a change to one is made to the other two:
- padding 14, no window decorations, no prompt when closing;
- a block cursor that doesn't blink;
- Shift+Insert pastes, Ctrl+Insert copies;
- Shift+Enter and Alt+Shift+Enter are sent as distinct keys (CSI-u), so apps such as Claude Code can tell them apart from Enter.

Terminal-specific keys:

| | |
|---|---|
| kitty | Cmd+1…0 go to a tab, Cmd+T new tab, Cmd+N new window (both in the current folder) |
| Ghostty | Cmd+Ctrl+Shift+Alt+arrows resize a split |
| Alacritty | Alt+←/→ jump a word, Cmd+←/→ go to the start/end of the line, Cmd+Backspace deletes the line, Cmd+-/= change the font size |

## tmux

| Key | |
|---|---|
| Ctrl+B | prefix |
| prefix r | reload `~/.config/tmux/tmux.conf` |
| prefix b | hide or show the status bar (handy when running herdr inside tmux) |
| prefix x | close the pane |
| prefix & | close the window |
| drag | select text; it's copied to the macOS clipboard |
| v (in copy mode) | start a selection (vi keys) |

The status bar is at the top, and windows are numbered from 1. Its colors are the terminal's color names, so tmux follows the theme with the terminal.

## Screensaver

`screensaver` takes the whole terminal and animates `~/.config/screensaver/text.txt` with [ttfx](https://github.com/omacom/ttfx) effects (a Rust port of TerminalTextEffects, as in Omarchy's screensaver) until a key is pressed. It uses the terminal's colors, so it follows the theme.

```sh
screensaver                       # matrix rain, then the text
screensaver --effect decrypt      # one effect; "random" picks one each round
screensaver --text banner.txt     # another text
```

`./install.sh screensaver` installs it. ttfx has no binaries or Homebrew formula, so the step builds it with cargo (`brew install rust` if you have none) at the commit pinned as `TTFX_REF` in `scripts/common`. The default text is copied from `.config/screensaver/text.txt`; edit it in the repo and re-run `./install.sh configs`. There's no idle trigger yet: you start it yourself.

## herdr

`.config/herdr/config.toml` is copied to `~/.config/herdr`. herdr takes the terminal's colors, so it follows the theme like tmux. Its prefix is **Ctrl+A**, since herdr usually runs inside tmux, which owns Ctrl+B. Edit the file in the repo and re-run `./install.sh configs`; `herdr config check` validates it and `herdr server reload-config` applies it to a running herdr. herdr itself isn't installed by the installer.

### Ghostty with herdr

Ghostty has no profiles, so `.config/ghostty/herdr.conf` overrides only the command (herdr instead of tmux) and is loaded on top of the main config by a second instance:

```sh
open -na Ghostty --args --config-file="$HOME/.config/ghostty/herdr.conf"
```

That window has no tmux, so use herdr's own prefix (Ctrl+A). Links open with Ctrl+click there (Shift+click is the tmux windows' way, via `tmux-open-link`). It needs herdr at `$(brew --prefix)/bin/herdr`.

## Opening links

Links open with **Shift+click** inside tmux in every terminal. That covers both URLs and the links programs print (`ls --hyperlink`, `gh`, Claude Code's file links). Only http, https and file links are opened.

| | In tmux | Outside tmux |
|---|---|---|
| Ghostty | Shift+click (tmux opens it) | Cmd+click |
| kitty | Shift+click | click |
| Alacritty | Shift+click | click |
