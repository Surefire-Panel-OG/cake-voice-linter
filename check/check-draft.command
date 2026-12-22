#!/bin/bash
# CAKE Voice Linter: check a Word document, Markdown file or text file on a Mac.
#
# Double-click this file and pick your draft. Or, in Terminal:
#     check/check-draft.command "Section 3.docx"
# Add --no-open to write the report without opening it.
#
# It needs Vale and nothing else. It does not use the network. The text of the draft goes straight
# from memory to Vale, so no temporary copy of the draft is ever written to disk.

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(dirname "$HERE")"

# A double-click does not always see the folders Homebrew uses, so add them. A copy of the vale
# program placed in this folder, or in the main linter folder, works too.
export PATH="$PATH:$HERE:$ROOT:/opt/homebrew/bin:/usr/local/bin:$HOME/go/bin"

VALE="$(command -v vale)"
if [ -z "$VALE" ]; then
  echo
  echo "Vale is not installed on this Mac, so nothing was checked."
  echo "Install it with:  brew install vale"
  echo "Or download it from https://github.com/vale-cli/vale/releases and put the file named"
  echo "vale in this folder: $HERE"
  echo
  exit 2
fi

exec /usr/bin/osascript -l JavaScript "$HERE/check-draft.jxa" "$VALE" "$ROOT/vale-offline.ini" "$@"
