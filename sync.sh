#!/usr/bin/env bash
#
# Push this Neovim config to a remote machine (one-way: local -> remote).
#
# Usage: ./sync.sh [user@]host[:path] [rsync options...]
#
#   ./sync.sh myserver                      # to ~/.config/nvim on myserver
#   ./sync.sh me@myserver:~/.config/nvim-basic
#   ./sync.sh myserver --delete --dry-run -v  # preview, including deletions
#   ./sync.sh myserver --delete             # also remove remote-only files

set -euo pipefail

if [[ $# -eq 0 || $1 == -* ]]; then
  echo "Usage: $0 [user@]host[:path] [rsync options...]" >&2
  exit 2
fi

target=$1
shift

host=${target%%:*}
path=
[[ $target == *:* ]] && path=${target#*:}
path=${path:-'~/.config/nvim'}

src=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

# Trailing slashes: copy the directory's contents, not the directory itself.
exec rsync -ah --progress --stats \
  --exclude='/.git' \
  --exclude='.gitignore' \
  --exclude='*.md' \
  --exclude='*.sh' \
  --exclude='.DS_Store' \
  "$@" \
  "$src/" "$host:${path%/}/"
