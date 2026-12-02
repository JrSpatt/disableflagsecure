#!/system/bin/sh
set -eu
stock=$1
tools=$2
miui=$3
packer=$4
work=$(pwd)
apktool() {
    dalvikvm -Djava.io.tmpdir="$work" -cp "$tools/apktool.jar" brut.apktool.Main \
        --aapt "$tools/aapt" "$@" > apktool.out 2>&1 || {
        rc=$?
        tail -n 8 apktool.out >&2
        exit "$rc"
    }
    rm -f apktool.out
}

unzip -l "$stock" | grep -q "[[:space:]]classes\.dex$" || { echo "services.jar içinde classes.dex yok." >&2; exit 1; }
echo "[1/3] services.jar açılıyor."
mkdir dex
apktool d -r "$stock" -o source
echo "[2/3] Metotlar yamalanıyor."
awk -v miui="$miui" '$1 != "miui" || miui == 1' "$tools/rules" > active.rules
awk '!seen[$2]++ { print $2 }' active.rules > classes.list
: > matches
for tree in source/smali source/smali_classes*; do
    [ -d "$tree" ] || continue
    case "$tree" in
        source/smali) entry=classes.dex ;;
        *) index=${tree##*_classes}
           case "$index" in ''|*[!0-9]*) exit 1 ;; esac
           entry=classes$index.dex ;;
    esac
    dir="$tree/com/android/server/wm"
    touched=0
    while IFS= read -r class; do
        file="$dir/$class.smali"
        [ -f "$file" ] || continue
        if awk -v manifest="$work/$entry.expected" -v matches="$work/matches" -f "$tools/patch.awk" active.rules "$file" > method.tmp; then
            mv method.tmp "$file"
            touched=1
        else
            rc=$?
            [ "$rc" = 3 ] || exit "$rc"
        fi
    done < classes.list
    if [ "$touched" = 1 ]; then
        echo "$entry" >> changed.list
    fi
done
awk '
    NR == FNR { if ($1 == "main") main[$2 "." $3] = 1; next }
    $0 in main { found = 1 }
    END { exit !found }
' active.rules matches || { echo "Ana isSecureLocked metodu bulunamadı." >&2; exit 1; }

echo "[3/3] DEX dosyaları derlenip doğrulanıyor."
apktool b source -o rebuilt.jar
rm -rf source
while IFS= read -r entry; do
    unzip -p rebuilt.jar "$entry" > "dex/$entry"
    [ -s "dex/$entry" ]
done < changed.list
rm -f rebuilt.jar
"$packer" "$stock" "$work/dex" "$work/final.jar"
apktool d -r final.jar -o verified
while IFS= read -r entry; do
    case "$entry" in
        classes.dex) tree=smali ;;
        *) index=${entry#classes}; tree=smali_classes${index%.dex} ;;
    esac
    unzip -p final.jar "$entry" > check.dex
    cmp "dex/$entry" check.dex
    : > "$entry.actual"
    while IFS= read -r class; do
        file="verified/$tree/com/android/server/wm/$class.smali"
        [ -f "$file" ] || continue
        if awk -v verify=1 -v manifest="$work/$entry.actual" -v matches=/dev/null \
            -f "$tools/patch.awk" active.rules "$file"; then
            :
        else
            rc=$?
            [ "$rc" = 3 ] || { echo "$entry: metot doğrulanamadı ($class)." >&2; exit 1; }
        fi
    done < classes.list
    cmp "$entry.expected" "$entry.actual" || { echo "$entry: metot veya annotation uyuşmuyor." >&2; exit 1; }
done < changed.list
sort -u matches > applied
awk 'NR == FNR { total++; next } { methods[++n] = $0 }
    END {
        printf "Yamalanan kural: %d/%d\n", n, total
        for (i = 1; i <= n; i++) print methods[i]
    }
' active.rules applied > result
