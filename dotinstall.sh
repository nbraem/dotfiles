#!/bin/bash
# Install dotfiles and dotvim with GNU Stow. Needs git and stow.
#
# Clones over HTTPS, so it works before SSH is set up (both repos are public),
# then switches the push URL to SSH. Safe to run again: existing clones are pulled.
set -euo pipefail

DIR="$HOME/.config/dotfiles"

for tool in git stow; do
    command -v "$tool" >/dev/null || { echo "$tool is not installed" >&2; exit 1; }
done

mkdir -p "$DIR"
for repo in dotfiles dotvim; do
    if [ -d "$DIR/$repo/.git" ]; then
        git -C "$DIR/$repo" pull --ff-only
        git -C "$DIR/$repo" submodule update --init --recursive
    else
        git clone --recurse-submodules "https://github.com/nbraem/$repo.git" "$DIR/$repo"
        git -C "$DIR/$repo" remote set-url --push origin "git@github.com:nbraem/$repo.git"
    fi
done

# Stow refuses to replace existing files: list them instead of linking anything.
for repo in dotfiles dotvim; do
    if ! stow -d "$DIR/$repo" -t "$HOME" --no --restow home 2>/dev/null; then
        echo "Files in the way for $repo (move them aside, e.g. to *.orig, and run again):" >&2
        stow -d "$DIR/$repo" -t "$HOME" --no --restow home 2>&1 | grep -E "existing target|cannot stow" >&2 || true
        exit 1
    fi
done

for repo in dotfiles dotvim; do
    stow -d "$DIR/$repo" -t "$HOME" --restow home
done

echo "Done. Open a new shell, then in tmux press prefix + I to install the tmux plugins."
