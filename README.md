# Snapmaker U1 – polski język ekranu

*English version below.*

> - **Nieoficjalny projekt – używasz na własne ryzyko.**
> - **Może unieważnić gwarancję.**
> - **Nie zawiera żadnych plików własnościowych Snapmakera.**

Nieoficjalne polskie tłumaczenie ekranu dotykowego Snapmaker U1 i skrypt, który wstawia je do oficjalnego firmware'u pobranego od Snapmakera. Firmware'u Snapmakera tu nie ma.

**Używasz na własną odpowiedzialność. Nie odpowiadam za żadne uszkodzenia drukarki, utratę danych ani gwarancji.** Projekt nie ma nic wspólnego ze Snapmakerem, a wgranie zmodyfikowanego firmware'u może unieważnić gwarancję.

## Jak to działa
Lista języków jest wpisana na stałe w programie ekranu, więc polski zajmuje miejsce tureckiego. W menu pojawia się „Polski", a turecki znika.

## Jak zrobić
Potrzebne: Docker, oficjalny plik firmware 2.1.2.159 ([wiki Snapmakera](https://wiki.snapmaker.com/en/snapmaker_u1/firmware/release_notes)) i pendrive FAT32.

1. Uruchom kreator i podaj plik:
   ```
   git clone https://github.com/mdrv95dd6s-hub/snapmaker-u1-polish
   cd snapmaker-u1-polish
   ./polski.sh
   ```
   Powstanie `polski_<wersja>.bin` w folderze `Snapmaker-U1-polski` na pulpicie.
2. Skopiuj plik na pendrive, razem z oficjalnym firmware'em (do powrotu).
3. Na drukarce (nic nie może się drukować): Ustawienia > O urządzeniu > Wersja firmware > Aktualizacja lokalna. Nie wyłączaj drukarki w trakcie.
4. Wybierz język „Polski".

Powrót: wgraj oficjalny firmware tą samą drogą. Każda oficjalna aktualizacja usuwa polski.

## Stan
Zrobione i sprawdzone tylko na Macu z procesorem Apple ARM64 i na jednej drukarce, z firmware'em 2.1.2.159. Na Macach z procesorem Intel, na Linuksie i na Windowsie nie sprawdzałem. Tłumaczenie jest kompletne, ale część napisów może się nie mieścić na ekranie.

## Uwagi mile widziane
Napisz w Issues, szczególnie o napisach, które wychodzą poza ekran albo są obcięte (najlepiej ze zdjęciem), oraz o błędach w tłumaczeniu i problemach po wgraniu. Poprawki można też przesyłać jako pull request do `pl-PL.json`. Pliki sprawdza `tools/check.py`, a długie napisy wskazuje `tools/dlugie.py`.

## Licencja
Tłumaczenie i skrypty: MIT. Firmware, oryginalne napisy i nazwa Snapmaker należą do Snapmakera. Na żądanie uprawnionego podmiotu usunę lub zmienię, co trzeba.

---

# Snapmaker U1 – Polish touchscreen language

> - **Unofficial – use at your own risk.**
> - **May void your warranty.**
> - **Does NOT contain any Snapmaker proprietary files.**

Unofficial Polish translation of the Snapmaker U1 touchscreen, plus a script that puts it into the official firmware you download from Snapmaker. This repository does not contain Snapmaker's firmware.

**Use at your own risk. I accept no responsibility for any damage to your printer, loss of data or warranty.** This project is not affiliated with Snapmaker, and flashing modified firmware may void your warranty.

## How it works
The language list is hard-coded in the touchscreen program, so Polish takes the place of Turkish. The menu shows "Polski" and Turkish is no longer available.

## How to use it
You need Docker, the official firmware file 2.1.2.159 ([Snapmaker wiki](https://wiki.snapmaker.com/en/snapmaker_u1/firmware/release_notes)) and a FAT32 USB drive.

1. Run the wizard and give it the file (the wizard's messages are in Polish):
   ```
   git clone https://github.com/mdrv95dd6s-hub/snapmaker-u1-polish
   cd snapmaker-u1-polish
   ./polski.sh
   ```
   It creates `polski_<version>.bin` in the `Snapmaker-U1-polski` folder on your Desktop.
2. Copy the file to the USB drive, together with the official firmware (to go back).
3. On the printer (nothing may be printing): Settings > About > Firmware Version > Local Update. Do not power off during the update.
4. Choose the language "Polski".

To go back, flash the official firmware the same way. Every official firmware update removes Polish.

## Status
Made and tested only on a Mac with an Apple ARM64 processor and on one printer, with firmware 2.1.2.159. Not tested on Intel Macs, Linux or Windows. The translation is complete, but some texts may not fit on the screen.

## Feedback welcome
Please open an issue, especially about text that runs off the screen or is cut off (a photo helps), translation mistakes and problems after flashing. Fixes can also be sent as pull requests to `pl-PL.json`. `tools/check.py` validates the files and `tools/dlugie.py` lists long texts.

## License
Translation and scripts: MIT. The firmware, original texts and the Snapmaker name belong to Snapmaker. I will remove or change anything on request of the rightful owner.

