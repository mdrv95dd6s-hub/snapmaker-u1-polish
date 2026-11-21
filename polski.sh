#!/usr/bin/env bash
# Polski język ekranu Snapmaker U1 — kreator krok po kroku.
# Uruchom:   ./polski.sh            (zapyta o plik)
#       lub: ./polski.sh /ścieżka/do/oficjalnego.bin
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
INTERAKTYWNIE=0; [ -t 0 ] && INTERAKTYWNIE=1
pauza() { [ "$INTERAKTYWNIE" = 1 ] && read -r -p "   Naciśnij Enter, aby przejść dalej... " _; echo; }
stop()  { echo; echo "   ✖ $*"; echo "   Nic nie zostało zmienione."; exit 1; }

echo "=============================================================="
echo " Snapmaker U1 — polski język ekranu (nieoficjalny)"
echo "=============================================================="
echo " Ten skrypt bierze OFICJALNY plik firmware, który pobierzesz sam od Snapmakera,"
echo " i robi z niego jego wersję z polskim językiem. Niczego nie wgrywa na drukarkę."
echo " Nie ponoszę odpowiedzialności za szkody. Wgrywasz na własne ryzyko (może unieważnić gwarancję)."
echo
pauza

# ---------- KROK 1 ----------
echo "KROK 1 z 4 — wskaż plik firmware"
echo "   Potrzebny jest ORYGINALNY plik Snapmakera (nie zmieniany przez nikogo), z końcówką .bin."
echo "   Pobierzesz go z: https://wiki.snapmaker.com/en/snapmaker_u1/firmware/release_notes"
echo "   Ważne: wersja pliku = wersja, którą chcesz mieć na drukarce. Sprawdzona: 2.1.2.159."
echo
PLIK="${1:-}"
if [ -z "$PLIK" ]; then
  echo "   Przeciągnij tu plik z Findera do okna Terminala i naciśnij Enter:"
  read -r -p "   > " PLIK
fi
PLIK="${PLIK%"${PLIK##*[![:space:]]}"}"; PLIK="${PLIK#"${PLIK%%[![:space:]]*}"}"
PLIK="${PLIK%\"}"; PLIK="${PLIK#\"}"; PLIK="${PLIK%\'}"; PLIK="${PLIK#\'}"; PLIK="${PLIK//\\ / }"; PLIK="${PLIK/#\~/$HOME}"
[ -n "$PLIK" ] || stop "Nie podano pliku."
[ -f "$PLIK" ] || stop "Nie ma takiego pliku: $PLIK"
case "$PLIK" in *.bin) ;; *) stop "To nie jest plik .bin: $PLIK" ;; esac
ROZMIAR=$(wc -c < "$PLIK" | tr -d " ")
[ "$ROZMIAR" -gt 100000000 ] || stop "Plik jest za mały na firmware U1 ($((ROZMIAR/1048576)) MB)."
echo "   Plik: $PLIK ($((ROZMIAR/1048576)) MB)"
echo "   Liczę sumę kontrolną SHA-256 (chwilę trwa)..."
SUMA=$( (shasum -a 256 "$PLIK" 2>/dev/null || sha256sum "$PLIK") | cut -d' ' -f1)
case "$SUMA" in
  9c50d511014937a07c0e9778fccfe36fbd3ad8c33f07877fa23b3227d75ca566) echo "   ✔ To oficjalny firmware 2.1.2.159. Ta wersja jest SPRAWDZONA na drukarce." ;;
  fbe8e4fd23d81cae51c09ae8787967d398071fa739ea475116e2f0de84f5a7a5) echo "   ✔ To oficjalny firmware 2.1.0.157. Ta wersja NIE była sprawdzona na drukarce." ;;
  *) echo "   ⚠ Nie znam tego pliku (suma $SUMA)."
     echo "     Nie mogę potwierdzić, że jest oryginalny ani jakiej wersji. Skrypt sam sprawdzi, czy pasuje."
     if [ "$INTERAKTYWNIE" = 1 ]; then read -r -p "     Kontynuować mimo to? Wpisz tak: " O; [ "$O" = "tak" ] || stop "Przerwano."; fi ;;
esac
pauza

# ---------- KROK 2 ----------
echo "KROK 2 z 4 — sprawdzam Dockera"
command -v docker >/dev/null || stop "Brak Dockera. Zainstaluj Docker (lub Colima) i uruchom ponownie."
docker info >/dev/null 2>&1 || stop "Docker jest zainstalowany, ale nie działa. Uruchom go i spróbuj jeszcze raz."
echo "   ✔ Docker działa"
pauza

# ---------- KROK 3 ----------
echo "KROK 3 z 4 — buduję polski firmware (kilka minut, nie przerywaj)"
if [ -d "$HOME/Desktop" ]; then WYJ="$HOME/Desktop/Snapmaker-U1-polski"; else WYJ="$HERE/wynik"; fi
mkdir -p "$WYJ" || stop "Nie mogę utworzyć katalogu $WYJ"
LOG="$(mktemp)"
WEJ="$PLIK"; KOPIA=""
case "$(cd "$(dirname "$PLIK")" && pwd)/" in "$HOME"/*) ;; *)
  echo "   Plik leży poza Twoim katalogiem domowym — robię tymczasową kopię, żeby Docker go widział."
  KOPIA="$WYJ/.wejscie.tmp"; cp "$PLIK" "$KOPIA" || stop "Nie mogę skopiować pliku."; WEJ="$KOPIA" ;; esac
docker run --rm -e HOST_UID="$(id -u)" -e HOST_GID="$(id -g)" -v "$HERE":/src:ro -v "$WEJ":/in/firmware.bin:ro -v "$WYJ":/out debian:stable-slim \
  bash /src/scripts/container-build.sh /in/firmware.bin /out 2>&1 | tee "$LOG"
WYNIK=$(grep '^WYNIK=' "$LOG" | tail -1 | cut -d= -f2-)
SHA=$(grep '^SHA256=' "$LOG" | tail -1 | cut -d= -f2-)
[ -n "$WYNIK" ] || stop "Budowa się nie powiodła (patrz komunikat powyżej)."
rm -f "$LOG" ${KOPIA:+"$KOPIA"}
pauza

# ---------- KROK 4 ----------
echo "KROK 4 z 4 — gotowe"
echo "   ✔ Plik: $WYJ/$WYNIK"
echo "   SHA-256: $SHA"
echo
echo " CO DALEJ (wgrywanie):"
echo "   1. Pendrive sformatuj jako FAT32 i skopiuj na niego plik $WYNIK (oraz oryginał, do powrotu)."
echo "   2. Drukarka (nic nie może się drukować): Ustawienia > O urządzeniu > Wersja firmware > Aktualizacja lokalna."
echo "   3. Wybierz plik $WYNIK, potwierdź i NIE wyłączaj drukarki."
echo "   4. Po restarcie wybierz język \"Polski\" (to pozycja, która była \"Türkçe\")."
echo
echo " KTÓRE DRUKARKI:"
echo "   • Wgrywanie na drukarkę z NIŻSZĄ wersją (np. firmware 2.1.0 → polski 2.1.2.159) to zwykła aktualizacja w górę — powinno działać."
echo "   • Wgrywanie wersji NIŻSZEJ niż ta, którą drukarka już ma (cofanie), nie było sprawdzane i może zostać odrzucone."
echo "   • Tłumaczenie jest zrobione dla rodziny 2.1.x. Pliki starsze (1.x, 2.0) mają inne napisy — skrypt zatrzyma się."
echo "   • Każda następna oficjalna aktualizacja firmware'u usuwa polski i trzeba go wgrać od nowa."
