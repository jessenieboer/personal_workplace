# shellcheck shell=bash
# Install a toolbox's practices into its readable mirror and, only when an
# eca dir is given, into .eca too (removing the .eca items an earlier install
# shipped but this one no longer does).
#
# Usage: practices_sync status|apply <built> <manifest> <eca> <mirror> <installed>
#   built      store dir shaped like practices/ (skills/<n>, agents/<f>, ...)
#   manifest   store file listing built's top-level items, one per line
#   eca        the project's .eca dir, shared by every toolbox; "" skips .eca
#   mirror     .toolboxes/<name>_toolbox/practices, replaced whole
#   installed  .toolboxes/<name>_toolbox/eca_manifest, the manifest last applied; "" when eca is ""
#
# Only items named in `installed` are ever removed from .eca, so other
# toolboxes' items and the user's own survive.
set -euo pipefail
mode=${1:-}
built=${2:-}
manifest=${3:-}
eca=${4:-}
mirror=${5:-}
installed=${6:-}

if [ -z "$mirror" ] || { [ -n "$eca" ] && [ -z "$installed" ]; }; then
  echo "usage: practices_sync status|apply <built> <manifest> <eca> <mirror> <installed>" >&2
  exit 2
fi

# A manifest line must be <dir>/<leaf>, with no empty, "." or ".." parts.
is_item() {
  local top=${1%%/*} leaf=${1#*/}
  case $1 in
  */*) ;;
  *) return 1 ;;
  esac
  case $top in '' | . | ..) return 1 ;; esac
  case $leaf in '' | . | .. | */*) return 1 ;; esac
}

status() {
  local item
  diff -r "$built" "$mirror" >/dev/null 2>&1 || return 1
  [ -z "$(find "$mirror" -type f -perm /222 -print -quit)" ] || return 1
  [ -n "$eca" ] || return 0
  cmp -s "$manifest" "$installed" || return 1
  while IFS= read -r item; do
    diff -r "$built/$item" "$eca/$item" >/dev/null 2>&1 || return 1
  done <"$manifest"
}

# True when another toolbox's manifest still lists the item.
shipped_elsewhere() {
  local other
  for other in "$(dirname "$installed")"/../*_toolbox/eca_manifest; do
    [ -f "$other" ] || continue
    [ "$other" -ef "$installed" ] && continue
    grep -qxF -- "$1" "$other" && return 0
  done
  return 1
}

apply() {
  local item tmp
  if [ -n "$eca" ] && [ -f "$installed" ]; then
    while IFS= read -r item; do
      is_item "$item" || continue
      grep -qxF -- "$item" "$manifest" && continue
      shipped_elsewhere "$item" && continue
      rm -rf -- "${eca:?}/$item"
    done <"$installed"
  fi

  rm -rf -- "$mirror"
  mkdir -p "$(dirname "$mirror")"
  cp -R --no-preserve=mode "$built" "$mirror"
  # Read-only so users don't edit the mirror; dirs stay writable so the next refresh can replace it.
  find "$mirror" -type f -exec chmod a-w {} +
  [ -n "$eca" ] || return 0
  mkdir -p "$eca"
  while IFS= read -r item; do
    rm -rf -- "${eca:?}/$item"
    mkdir -p "$(dirname "$eca/$item")"
    cp -R --no-preserve=mode "$built/$item" "$eca/$item"
  done <"$manifest"

  tmp=$(mktemp "$installed.XXXXXX")
  trap 'rm -f "$tmp"' EXIT
  cp "$manifest" "$tmp"
  chmod 0644 "$tmp"
  mv "$tmp" "$installed"
}

case $mode in
status) status ;;
apply) apply ;;
*)
  echo "practices_sync: unknown mode '$mode'" >&2
  exit 2
  ;;
esac
