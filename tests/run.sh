#!/usr/bin/env bash
# Test suite for the CAKE Voice Linter.
# Run from anywhere:   bash tests/run.sh
# Needs Vale 3 (brew install vale) and Python 3. Nothing else.
set -euo pipefail

TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$TESTS_DIR/.." && pwd)"

if ! command -v vale >/dev/null 2>&1; then
  echo "FAIL: vale not found. Install it with: brew install vale" >&2
  exit 2
fi
if ! command -v python3 >/dev/null 2>&1; then
  echo "FAIL: python3 not found." >&2
  exit 2
fi

cd "$ROOT"

# A clean checkout has no community packages (they are gitignored). Fetch them once.
if [ ! -d styles/write-good ] || [ ! -d styles/Readability ]; then
  echo "Packages missing; running vale sync ..."
  vale --config .vale.ini sync
fi

echo "$(vale --version) | config: $ROOT/.vale.ini"
exec python3 -I "$TESTS_DIR/check.py" "$ROOT"
