SKIPUNZIP=1
STOCK=/system/framework/services.jar
WORK=$(mktemp -d "$TMPDIR/dfs.XXXXXX") || abort "Geçici klasör oluşturulamadı."

fail() {
    rm -rf "$WORK"
    abort "$1"
}

API=$(getprop ro.build.version.sdk)
[ "$API" -ge 31 ] || fail "Android 12 veya üzeri gerekli."
if [ -f /data/adb/modules/DisableFlagSecure/system/framework/services.jar ] &&
   cmp -s "$STOCK" /data/adb/modules/DisableFlagSecure/system/framework/services.jar; then
    fail "Önce etkin sürümü kapatıp telefonu yeniden başlatın."
fi
T="$WORK/META-INF/tools"
ABI=$(getprop ro.product.cpu.abi)
case "$ABI" in
    arm64-v8a) arch=arm64 ;;
    armeabi-v7a|armeabi) arch=arm ;;
    *) fail "Desteklenmeyen ABI: $ABI" ;;
esac
for name in apktool.jar aapt patch.awk patch.sh rules probe.jar "$arch/jarpack"; do
    unzip -o "$ZIPFILE" "META-INF/tools/$name" -d "$WORK" >/dev/null || fail "Araç çıkarılamadı: $name"
done
PACKER="$T/$arch/jarpack"
chmod 755 "$T/aapt" "$PACKER" || fail "Araç izinleri ayarlanamadı."
mkdir "$WORK/probe" &&
    unzip -p "$T/probe.jar" classes.dex > "$WORK/probe/classes.dex" &&
    "$PACKER" "$T/probe.jar" "$WORK/probe" "$WORK/probe-out.jar" &&
    unzip -p "$WORK/probe-out.jar" classes.dex > "$WORK/probe-out.dex" &&
    cmp -s "$WORK/probe/classes.dex" "$WORK/probe-out.dex" || fail "Arşiv aracı çalışmadı ($ABI)."
unzip -p "$ZIPFILE" module.prop > "$MODPATH/module.prop" || fail "Modül bilgisi okunamadı."
MIUI=0
case "$(getprop ro.miui.ui.version.name)$(getprop ro.mi.os.version.name)" in
    ?*) ui_print "MIUI ek yaması: Ses+ açar, Ses− atlar (6 sn)."
        key=$(timeout 6 getevent -l 2>/dev/null | awk '/KEY_VOLUME(UP|DOWN).*DOWN/ {print; exit}')
        case "$key" in *KEY_VOLUMEUP*) MIUI=1;; esac ;;
esac
case "$MIUI" in 1) choice=açık ;; *) choice=kapalı ;; esac
ui_print "API $API | MIUI ek yaması $choice"
(
    cd "$WORK" || exit 1
    shell=$(readlink /proc/$$/exe)
    case "$shell" in
        *busybox*) "$shell" ash "$T/patch.sh" "$STOCK" "$T" "$MIUI" "$PACKER" ;;
        *) sh "$T/patch.sh" "$STOCK" "$T" "$MIUI" "$PACKER" ;;
    esac
) || fail "Yama uygulanamadı."
mkdir -p "$MODPATH/system/framework" &&
    mv "$WORK/final.jar" "$MODPATH/system/framework/services.jar" || {
    df -h "$MODPATH" >&2
    fail "Modül yazılamadı."
}
set_perm "$MODPATH/system/framework/services.jar" 0 0 0644 || fail "Dosya izni ayarlanamadı."
while IFS= read -r line; do ui_print "$line"; done < "$WORK/result"
rm -rf "$WORK"
# Remove only files written by the v3 service.
rm -f /data/dfs/service.log /data/dfs/.v3_installed
rmdir /data/dfs 2>/dev/null || :
