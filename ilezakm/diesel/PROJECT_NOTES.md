# PROJECT NOTES – IleZaKm: „Jak działa silnik diesla”

## Status
- [x] Etap 1–2: analiza, fact-check, beat table (zaakceptowane, hook A)
- [x] Etap 3: model i kadry kluczowe obok referencji (zaakceptowane: „tak, wygeneruj pełen film”)
- [x] Etap 4: render 1080×1920 + wersje dźwiękowe, hooki, okładki, SRT
- [x] Etap 5: 2 rundy kontroli (`DECYZJE_I_QA.md`)

## Ustalenia z Tobą
1. Beat table i hook A: tak.
2. Logo: granatowo-turkusowe (`project/assets/logo_ilezakm.png`).
3. Branding: STARY, spójny z Launch Control. Paleta z nowego briefu nie jest używana. W `ETAP_1-2_...md` lista kolorów jest więc nieaktualna.
4. Ekrany aplikacji: makiety w brandingu IleZaKm z przykładowymi danymi.
5. Muzyka: według mojego uznania → osobna wersja z cichym, własnym podkładem.
6. „CYKLE / MIN” + przypis „1 cykl = 2 obroty wału”: tak.
7. Dużo profesjonalnych animacji motion design.

## Jak zbudować ponownie
```
cd project
TMPDIR=/ścieżka/tmp ./build_all.sh <lektor.mp3> ../export        # MASTER4K=0 pomija 4K
node render.mjs --out kadry/ --stills 13.5,28.4 [--hook A|B|C] [--nocap] [--cover]
```
Podgląd w przeglądarce: `project/index.html?t=36.4` (`s=2` daje 4K).

## Pliki
- `project/lib.js` – wspólne narzędzia (easing, tekst, panele, ikony, logo, tła), wspólne z Launch Control
- `project/film.js` – model cylindra, kamery, gaz, sceny, napisy
- `project/timings.json` / `.js` – słowa lektora (faster-whisper medium + ręczna korekta do scenariusza)
- `project/audio/sfx.py` – synteza SFX i muzyki; `project/audio/mix.py` – miks i głośność
- `CUT_LIST.md`, `CUE_SHEET.md`, `DECYZJE_I_QA.md`
- `export/` – gotowe pliki (poza repozytorium)

## Głośność
Zmierzone: −14,3 do −14,4 LUFS, szczyt −1,8 dBTP (wszystkie wersje).
