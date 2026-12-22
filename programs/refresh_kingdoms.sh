#!/usr/bin/env bash
# Update every devenv project under ~/endeavors to the latest version of my toolboxes.
# Usage: refresh_kingdoms.sh [ROOT_DIR]   (default: ~/endeavors)
# First runs refresh_toolboxes.sh so the toolboxes themselves are fresh. Then, for each
# project (a directory with devenv.yaml), runs devenv update, refreshes the devenv caches,
# and runs direnv allow if there is an .envrc and direnv is installed.
# Continues on failure and shows full error output. At the end, lists what failed and exits 1.

set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
ROOT_DIR="${1:-$HOME/endeavors}"

# ~/endeavors is a bind mount from the external drive (wd-1T); when ROOT_DIR is
# ~/endeavors or inside it, do nothing if the drive is not up.
root_real=$(realpath -m "$ROOT_DIR")
endeavors_real=$(realpath -m "$HOME/endeavors")
case "$root_real" in
    "$endeavors_real" | "$endeavors_real"/*)
        if ! mountpoint -q "$HOME/endeavors"; then
            echo "❌ ~/endeavors is not mounted (wd-1T missing?). Nothing done." >&2
            exit 1
        fi
        ;;
esac

failed=()

echo "🧰 Refreshing toolboxes first"
echo "==================================================="
if ! "$SCRIPT_DIR/refresh_toolboxes.sh"; then
    failed+=("toolboxes (see refresh_toolboxes.sh output above)")
    echo "   ⚠️  Toolbox refresh had failures; continuing with projects"
fi

echo "🚀 Starting devenv refresh under: $ROOT_DIR"
echo "==================================================="

# Commands read /dev/null so they cannot eat the find list on stdin.
# Skip git internals, generated toolbox dirs, node_modules, devenv/direnv state,
# and personal_workplace (its toolboxes were refreshed above).
while IFS= read -r -d '' file; do
    dir=$(dirname "$file")
    echo "📁 Processing: $dir"

    if (
        cd "$dir" || { echo "❌ ERROR: Failed to cd into $dir" >&2; exit 1; }

        echo "   🔄 Running: devenv update"
        devenv update || { echo "   ❌ Failed: devenv update" >&2; exit 1; }

        echo "   🔄 Running: devenv shell --refresh-eval-cache --refresh-task-cache"
        devenv shell --refresh-eval-cache --refresh-task-cache -- true ||
            { echo "   ❌ Failed: devenv shell refresh" >&2; exit 1; }

        # The emacs/standard_project toolboxes write .envrc on shell entry, so allow it last.
        if [ -f .envrc ] && command -v direnv >/dev/null; then
            echo "   🔄 Running: direnv allow"
            direnv allow . || { echo "   ❌ Failed: direnv allow" >&2; exit 1; }
        fi
    ) </dev/null; then
        echo "   ✅ Finished successfully"
    else
        failed+=("$dir")
        echo "   ⚠️  Recorded as FAILED"
    fi
    echo "---------------------------------------------------"
done < <(find "$ROOT_DIR" \
    \( -name .git -o -name .toolboxes -o -name node_modules -o -name .devenv -o -name .direnv -o -name personal_workplace \) -prune \
    -o -type f -name devenv.yaml -print0 | sort -z)

echo "==================================================="
if ((${#failed[@]} > 0)); then
    echo "⚠️  The following had errors:" >&2
    printf '   • %s\n' "${failed[@]}" >&2
    exit 1
fi
echo "✅ No errors occurred. All refreshes completed successfully!"
