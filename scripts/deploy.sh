#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "$0")/.." && pwd)
repo=${1:-https://github.com/JrSpatt/disableflagsecure.git}
version=$(sed -n 's/^version=//p' "$root/module/module.prop" | tr -d '\r')
files=(.gitattributes README.md LICENSE deploy.cmd scripts/deploy.sh module licenses downloads)
for file in "${files[@]}" "downloads/DisableFlagSecure_${version}.zip"; do
    [[ -e "$root/$file" ]] || { echo "Eksik dosya: $file" >&2; exit 1; }
done

temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT
git -c init.defaultBranch=main clone -- "$repo" "$temp/repo"
cd "$temp/repo"
branch=$(git symbolic-ref --short HEAD)
for file in "${files[@]}"; do
    # Git tracks symlinks on Linux. Do not copy through any from a remote tree.
    relative="$file"
    while [[ "$relative" != "." ]]; do
        [[ ! -L "$relative" ]] || { echo "Hedef sembolik bag: $relative" >&2; exit 1; }
        relative=$(dirname -- "$relative")
    done
    if [[ -d "$file" ]] && [[ -n "$(find "$file" -type l -print -quit)" ]]; then
        echo "Hedef klasorde sembolik bag var: $file" >&2
        exit 1
    fi
    if [[ -d "$root/$file" ]]; then
        mkdir -p -- "$file"
        cp -R -- "$root/$file/." "$file/"
    else
        mkdir -p -- "$(dirname -- "$file")"
        cp -- "$root/$file" "$file"
    fi
done
git add -- "${files[@]}"
git update-index --chmod=+x -- module/META-INF/com/google/android/update-binary \
    module/META-INF/tools/arm/jarpack module/META-INF/tools/arm64/jarpack
if git diff --cached --quiet; then
    echo "Depo zaten guncel."
    exit 0
fi
git commit -m "DisableFlagSecure $version"
git push origin "HEAD:refs/heads/$branch"
echo "GitHub aktarimi tamamlandi ($branch)."
