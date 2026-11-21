#!/usr/bin/env bash
# Copy the verification harness into your own implementation repository.
#   tools/export-harness.sh TARGET_ROOT [--toolchain]
# Creates TARGET_ROOT/ps1-verify/ (tools/, common/ and every chapter's verify/ folder, in the book's
# layout) and TARGET_ROOT/verify.sh, a wrapper:  ./verify.sh 7 [-v] [--keep]  checks TARGET_ROOT/ch07.
# Safe to re-run to update the harness. With --toolchain, also runs the copy's tools/setup.sh.
set -euo pipefail
BOOK="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
[[ $# -ge 1 && "$1" != -* ]] || { echo "usage: $0 TARGET_ROOT [--toolchain]" >&2; exit 2; }
mkdir -p "$1"
TARGET="$(cd "$1" && pwd)"
[[ "$TARGET" != "$BOOK" && "$TARGET" != "$BOOK"/* ]] || { echo "TARGET_ROOT must be outside the book checkout" >&2; exit 2; }
DEST="$TARGET/ps1-verify"
mkdir -p "$DEST"
rsync -a --delete --exclude __pycache__ --exclude '.toolchain' "$BOOK/tools" "$BOOK/common" "$DEST/"
rsync -a --delete --prune-empty-dirs --include='*/' --include='verify/***' --exclude='*' "$BOOK/parts" "$DEST/"
cat > "$TARGET/verify.sh" <<'W'
#!/usr/bin/env bash
# ./verify.sh N [-v] [--keep] [--timeout S]   check the project in ./chNN with the book's harness
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[[ "${1:-}" =~ ^[0-9]+$ ]] || { echo "usage: $0 CHAPTER_NUMBER [verify.sh options]" >&2; exit 2; }
n="$(printf '%02d' "$((10#$1))")"; shift
v=( "$here"/ps1-verify/parts/*/ch"$n"-*/verify/verify.sh )
[[ -x "${v[0]}" ]] || { echo "no verifier for chapter $n" >&2; exit 2; }
exec "${v[0]}" "$here/ch$n" "$@"
W
chmod +x "$TARGET/verify.sh"
echo "Harness copied to $DEST; wrapper written to $TARGET/verify.sh"
if [[ "${2:-}" == "--toolchain" ]]; then
  "$DEST/tools/setup.sh"
else
  echo "Next: install the toolchain with  $DEST/tools/setup.sh   (or: export PS1BOOK_TOOLCHAIN=$BOOK/.toolchain)"
fi
