#!/usr/bin/env bash
#
# Tests screensaver with a stub ttfx in a throwaway HOME: the options it hands to
# ttfx, its refusals, and that it runs in a real pty, takes the alternate screen
# and leaves on a key press with the cursor back.
#
#   bash tests/screensaver-test.sh     (from the repo root)

set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
COMMAND="$ROOT/local/bin/screensaver"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

pass() { echo "ok - $1"; }
fail() { echo "not ok - $1" >&2; [[ -z ${2:-} ]] || echo "$2" >&2; exit 1; }

home="$tmp/home"
mkdir -p "$home/.config/screensaver" "$tmp/bin"
printf 'hello\n' >"$home/.config/screensaver/text.txt"
# Records its arguments and input, then stays up like an effect still running.
cat >"$tmp/bin/ttfx" <<STUB
#!/bin/sh
echo "\$*" >>"$tmp/args"
cat >"$tmp/input"
sleep 30
STUB
chmod +x "$tmp/bin/ttfx"

# --- refusals, without a terminal ----------------------------------------------------
ss() { env HOME="$home" PATH="$tmp/bin:$PATH" "$COMMAND" "$@"; }
! ss --bogus >/dev/null 2>"$tmp/err" || fail "an unknown option is refused"
grep -q 'unknown option "--bogus"' "$tmp/err" || fail "and named" "$(cat "$tmp/err")"
! ss --effect 'x;y' </dev/null >/dev/null 2>"$tmp/err" || fail "an odd effect name is refused"
grep -q 'lowercase letters' "$tmp/err" || fail "and explained" "$(cat "$tmp/err")"
! env HOME="$home" PATH="/usr/bin:/bin" "$COMMAND" </dev/null >/dev/null 2>"$tmp/err" || fail "a missing ttfx is refused"
grep -q 'ttfx is not installed' "$tmp/err" || fail "and explained" "$(cat "$tmp/err")"
! ss --text "$tmp/none" </dev/null >/dev/null 2>"$tmp/err" || fail "a missing text is refused"
grep -q 'no text at' "$tmp/err" || fail "and explained" "$(cat "$tmp/err")"
ss --help | grep -q -- '--effect' || fail "--help shows the usage"
pass "bad options, effects, texts and a missing ttfx are refused"

# --- a real run, through a pty -----------------------------------------------------------
export HOME_DIR="$home" COMMAND STUB_PATH="$tmp/bin" TMP="$tmp"
python3 - <<'PY' || fail "it runs in a terminal and leaves on a key press"
import os, pty, select, sys, time

def run(extra):
    env = dict(os.environ, HOME=os.environ["HOME_DIR"], PATH=os.environ["STUB_PATH"] + ":" + os.environ["PATH"], TERM="xterm-256color")
    pid, fd = pty.fork()
    if pid == 0:
        os.execvpe(os.environ["COMMAND"], [os.environ["COMMAND"]] + extra, env)
    out = b""
    def drain(seconds):
        nonlocal out
        end = time.time() + seconds
        while time.time() < end:
            if select.select([fd], [], [], 0.1)[0]:
                try:
                    out += os.read(fd, 65536)
                except OSError:
                    return
    drain(2)
    os.write(fd, b"x")
    drain(3)
    _, status = os.waitpid(pid, 0)
    return out, status

args = f"{os.environ['TMP']}/args"
out, status = run([])
if not os.WIFEXITED(status) or os.WEXITSTATUS(status) != 0:
    sys.exit(f"exit status {status}, output {out!r}")
if b"\x1b[?1049h" not in out or b"\x1b[?25l" not in out:
    sys.exit("it did not take the alternate screen and hide the cursor")
if not out.rstrip().endswith(b"\x1b[?25h\x1b[?1049l"):
    sys.exit(f"it did not restore the screen and cursor: {out[-40:]!r}")
got = open(args).read().split("\n")[0]
if got != "--canvas-width 0 --canvas-height 0 --anchor-canvas c --anchor-text c matrix":
    sys.exit(f"ttfx got {got!r}")
if open(f"{os.environ['TMP']}/input").read() != "hello\n":
    sys.exit("ttfx did not get the text on stdin")

os.remove(args)
run(["--effect", "random"])
if "--random-effect" not in open(args).read():
    sys.exit("random did not pick --random-effect")
os.remove(args)
run(["--effect", "decrypt"])
if not open(args).read().strip().endswith("anchor-text c decrypt"):
    sys.exit("the effect is not the last argument")
PY
pass "it draws on the alternate screen, passes the options, and leaves on a key press"

echo "all screensaver tests passed"
