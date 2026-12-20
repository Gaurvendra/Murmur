#!/bin/bash
# Assemble a verified standalone package. No privileged commands.
set -euo pipefail
cd "$(dirname "$0")"
base='https://github.com/Gaurvendra/Murmur/releases/download/v1.3.0'
pkg=Murmur-1.3.pkg
digest=bfa45e294bf1fb0e43d63572cd955a4b305414cf92591b520d098edcf7d5539b
verify() { printf '%s  %s\n' "$1" "$2" | shasum -a 256 -c -; }
if [[ ! -e "$pkg" ]]; then
    parts=()
    while read -r sum file; do
        if [[ ! -f "$file" ]]; then
            echo "Downloading $file"
            curl --fail --location --retry 4 --continue-at - --output "$file.partial" "$base/$file"
            verify "$sum" "$file.partial"
            mv "$file.partial" "$file"
        else
            verify "$sum" "$file"
        fi
        parts+=("$file")
    done <<'PARTS'
3684efe13bfce45403b241c6b28dcde19d31073d6977034df728605d1ad614be  Murmur-1.3.pkg.part01
f5485cc04c1344f8e13c2bd77eb42270bfd88dfe86a2d6bfbf0b296af58e93fd  Murmur-1.3.pkg.part02
987f16646ccc1ec327a7c5ffc0c8fda7c40f67c3d6c348658891487728ca44a7  Murmur-1.3.pkg.part03
916c547472e1b70977f7dfb7269f26e71eb3202a767b0b288aaae882d396614a  Murmur-1.3.pkg.part04
92ae7a4cc3005954ecc2dc153ac79e80f60b58d9caa2c32858b35e81940fc614  Murmur-1.3.pkg.part05
7b6be2dd37ccf7b541d2ba4d4d249f857187195c8a36f83d8d95068073ea517d  Murmur-1.3.pkg.part06
PARTS
    echo "Joining the six parts…"
    cat "${parts[@]}" > "$pkg.assembling"
    verify "$digest" "$pkg.assembling"
    mv "$pkg.assembling" "$pkg"
else
    verify "$digest" "$pkg"
fi
echo "Your complete offline installer is in $PWD"
if [[ "${1:-}" != --no-open ]]; then open "$pkg"; fi
