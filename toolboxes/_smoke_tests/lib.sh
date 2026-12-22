# shellcheck shell=bash
# Shared helpers for the toolbox smoke tests. Source it from a fixture's
# check.sh (after `set -euo pipefail`):
#
#   # shellcheck source=../lib.sh
#   source "$(dirname "$0")/../lib.sh"
#
#   smoke_setup [extra paths to wipe...]   cd into the fixture, wipe its
#                                         generated files, start the log
#   smoke_enter_tty                       enter the shell under a pseudo-tty
#   fail MSG                              print "FAIL: MSG" and exit 1
#   assert_no_eca                         no .eca dir and no eca_manifest
#
# `log` is the captured tty output. smoke_cleanup runs on EXIT and removes
# the log plus every path listed in smoke_cleanup_paths; a fixture adds to
# that list instead of replacing the trap.

log=
smoke_cleanup_paths=()

fail() {
  echo "FAIL: $*"
  exit 1
}

smoke_cleanup() {
  [ -z "$log" ] || rm -f "$log"
  if [ "${#smoke_cleanup_paths[@]}" -gt 0 ]; then
    rm -rf "${smoke_cleanup_paths[@]}"
  fi
}

# shellcheck disable=SC2119
smoke_setup() {
  cd "$(dirname "$0")" || exit 1
  rm -rf .devenv .devenv.* .direnv .dir-locals.el .envrc .toolboxes .eca .gitignore devenv.lock "$@"
  log=$(mktemp)
  trap smoke_cleanup EXIT
}

# Enter the fixture's shell under a pseudo-tty, so the announce line is
# printed, and capture the output in $log.
smoke_enter_tty() {
  script -qec "devenv shell -- true" "$log" >/dev/null || {
    tail -30 "$log"
    exit 1
  }
}

# Nothing is copied into .eca, and no eca manifest is kept.
assert_no_eca() {
  [ ! -e .eca ] || fail ".eca was created"
  [ -z "$(find .toolboxes -name eca_manifest -print -quit 2>/dev/null)" ] \
    || fail "eca_manifest was written"
}
