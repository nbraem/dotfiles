#!/bin/bash
# Write the installed Homebrew packages and Flatpaks to Brewfile, leaving out
# what the OS installs by itself, so the file lists only my own choices.
#
# The defaults come from the OS's own lists (on Bluefin):
#   /usr/share/flatpak/preinstall.d/*.preinstall        Flatpaks
#   /usr/share/ublue-os/homebrew/preinstall.d/*.Brewfile Homebrew
# Without those folders nothing is filtered.
#
# Restore with: brew bundle --file=Brewfile
set -euo pipefail

out="$(cd "$(dirname "$0")" && pwd)/Brewfile"
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

brew bundle dump --file="$tmp" --force --no-describe

python3 - "$tmp" "$out" <<'EOF'
import glob, re, sys

src, dst = sys.argv[1], sys.argv[2]
entry = re.compile(r'^(brew|cask|tap|flatpak) "([^"]+)"')

def key(kind, name):
    # Casks and formulas may be written with or without their tap prefix.
    return (kind, name if kind == "tap" else name.split("/")[-1])

defaults = set()
for f in glob.glob("/usr/share/flatpak/preinstall.d/*.preinstall"):
    for m in re.finditer(r"^\[Flatpak Preinstall ([^\]]+)\]", open(f).read(), re.M):
        defaults.add(("flatpak", m.group(1)))
for f in glob.glob("/usr/share/ublue-os/homebrew/preinstall.d/*.Brewfile"):
    for line in open(f):
        m = entry.match(line)
        if m:
            defaults.add(key(*m.groups()))

kept, removed = [], 0
for line in open(src):
    m = entry.match(line)
    if m and key(*m.groups()) in defaults:
        removed += 1
        continue
    kept.append(line)

open(dst, "w").writelines(kept)
print(f"{dst}: {sum(1 for l in kept if entry.match(l))} entries, {removed} OS defaults left out")
EOF
