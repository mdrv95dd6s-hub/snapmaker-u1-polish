#!/usr/bin/env bash
# Uruchamiany WEWNĄTRZ kontenera Linux (jako root) przez polski.sh. Nie uruchamiaj go bezpośrednio na swoim systemie.
# Wejście: oficjalny plik firmware Snapmakera (.bin). Wyjście: katalog, w którym powstaje polski_<wersja>.bin.
set -euo pipefail
IN="$1"; OUTDIR="$2"
SRC=/src                      # katalog repozytorium (zamontowany tylko do odczytu)
TOOLS_REPO=https://github.com/paxx12-snapmaker-u1/SnapmakerU1-Extended-Firmware
TOOLS_SHA=4eda2d5191adca26c32033166fe5dfab150c2ce3   # narzędzia do pakowania firmware (GPL-3.0, autorzy paxx12 i horzadome)
W=/work; rm -rf "$W"; mkdir -p "$W"
krok() { echo; echo "   --- $* ---"; }

krok "A. Przygotowuję narzędzia w kontenerze"
apt-get update -qq >/dev/null
DEBIAN_FRONTEND=noninteractive apt-get install -y -qq build-essential libssl-dev squashfs-tools zstd file python3 git ca-certificates >/dev/null
git init -q "$W/paxx" && git -C "$W/paxx" fetch -q --depth 1 "$TOOLS_REPO" "$TOOLS_SHA" && git -C "$W/paxx" checkout -q FETCH_HEAD
for t in rk2918_tools upfile; do
  make -C "$W/paxx/tools/$t" >/dev/null 2>&1 || { echo "BŁĄD: nie udało się zbudować narzędzia $t"; exit 1; }
done
UP="$W/paxx/tools/upfile/upfile"; RK="$W/paxx/tools/rk2918_tools"
unpack() { mkdir -p "$2"; (cd "$2" && "$UP" unpack "$1" >/dev/null && "$RK/img_unpack" update.img rk-loader.img rk-rom.img >/dev/null && "$RK/afptool" -unpack rk-rom.img rk-unpacked >/dev/null); }
pack()   { (cd "$1" && "$RK/afptool" -pack rk-unpacked rk-rom.new.img >/dev/null && "$RK/img_maker" rk-loader.img rk-rom.new.img update.img >/dev/null && "$UP" pack "$2" >/dev/null); }

krok "B. Rozpakowuję Twój plik firmware (kilka warstw, to chwilę trwa)"
unpack "$IN" "$W/b"
unpack "$IN" "$W/orig"      # nietknięta kopia do porównania na końcu
R="$W/b/rk-unpacked/rootfs.img"
unsquashfs -d "$W/rootfs" "$R" >/dev/null
L="$W/rootfs/home/lava/resource"
if [ ! -f "$L/locales/tr-TR.json" ] || [ ! -f "$L/text/exception_tr-TR.json" ]; then
  echo "BŁĄD: w tym pliku nie ma plików językowych Snapmakera U1. To nie jest oficjalny firmware U1."; exit 1
fi
FULL=$(cat "$W/rootfs/etc/FULLVERSION" 2>/dev/null || echo "nieznana")
VER=${FULL%%_*}
echo "   Wersja firmware w pliku: $VER"

krok "C. Sprawdzam, czy tłumaczenie pasuje do tej wersji"
if ! (cd "$SRC" && python3 tools/check.py "$L/locales/en-GB.json" "$L/text/exception_en-GB.json"); then
  echo
  echo "BŁĄD: napisy w firmware $VER różnią się od tych, do których zrobiłem tłumaczenie (rodzina 2.1.x)."
  echo "      Nie buduję, bo tłumaczenie mogłoby źle działać. Użyj pliku 2.1.x albo zgłoś to w Issues."
  exit 1
fi

krok "D. Podmieniam turecki na polski"
cp "$SRC/pl-PL.json" "$L/locales/tr-TR.json"
cp "$SRC/exception_pl-PL.json" "$L/text/exception_tr-TR.json"
echo "   tr-TR.json i exception_tr-TR.json zastąpione polskim tłumaczeniem"

krok "E. Zmieniam napis w menu: Türkçe -> Polski"
python3 - "$W/rootfs/usr/bin/gui" <<'E'
import sys
p = sys.argv[1]; b = bytearray(open(p, 'rb').read())
old = "Türkçe".encode(); new = "Polski".encode()
n = b.count(old + b"\0"); print("   znalezionych miejsc z napisem Türkçe:", n)
assert n == 1, "Oczekiwano dokładnie jednego miejsca - ta wersja firmware nie jest obsługiwana"
i = b.index(old + b"\0"); b[i:i + len(old) + 1] = new + b"\0" * (len(old) + 1 - len(new))
open(p, 'wb').write(b)
print("   napis zmieniony na Polski")
E

krok "F. Buduję nowy firmware (to najdłuższy krok, kilka minut)"
COMP=$(unsquashfs -s "$R" | awk '/^Compression/{print $2}'); BS=$(unsquashfs -s "$R" | awk '/^Block size/{print $3}')
mksquashfs "$W/rootfs" "$W/b/rk-unpacked/rootfs-v2.img" -comp "$COMP" -b "$BS" -noappend >/dev/null
mv "$W/b/rk-unpacked/rootfs-v2.img" "$R"
OUT="$OUTDIR/polski_${VER}.bin"
pack "$W/b" "$OUT"

krok "G. Sprawdzam gotowy plik (rozpakowuję go i porównuję z tym, co zamierzałem)"
unpack "$OUT" "$W/v"
unsquashfs -d "$W/vroot" "$W/v/rk-unpacked/rootfs.img" >/dev/null
cmp "$W/vroot/home/lava/resource/locales/tr-TR.json" "$SRC/pl-PL.json"
diff -rq --no-dereference "$W/rootfs" "$W/vroot" >/dev/null
for f in $(ls "$W/orig/rk-unpacked"); do
  [ "$f" = rootfs.img ] && continue
  cmp -s "$W/orig/rk-unpacked/$f" "$W/v/rk-unpacked/$f" || { echo "BŁĄD: część $f różni się od oryginału"; exit 1; }
done
echo "   OK: plik zawiera polskie tłumaczenie, system plików i pozostałe części obrazu bez innych zmian"
[ -n "${HOST_UID:-}" ] && chown "$HOST_UID:${HOST_GID:-$HOST_UID}" "$OUT" || true
echo "WYNIK=$(basename "$OUT")"
echo "SHA256=$(sha256sum "$OUT" | cut -d' ' -f1)"
