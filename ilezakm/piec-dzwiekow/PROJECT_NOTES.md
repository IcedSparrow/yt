# PROJECT NOTES – IleZaKm: „5 dźwięków samochodu, których nigdy nie powinieneś ignorować!”

## Status
- [x] Etap 1–2: analiza, fact-check, beat table (`ETAP_1-2_ANALIZA_I_BEAT_TABLE.md`) – zaakceptowane
- [x] Etap 3: style frames obok referencji (`style_frames/`) – zaakceptowane („tak, akceptuję”)
- [x] Etap 4: zasoby AI (zdjęcia + 2 klipy), przekroje w kodzie, 5 dźwięków usterek
- [x] Etap 5–6: montaż, animacje, sound design, muzyka, miks
- [x] Etap 7: dwie rundy QA (`DECYZJE_I_QA.md`)

## Ustalenia z Tobą
1. Bez twarzy – układ wzorowany na przysłanym filmie (nagłówek u góry, obraz w środku, napisy niżej). Z referencji nie skopiowano treści, haseł ani kwot.
2. Luki ~1 s na dźwięki usterek – OK (głos nie jest przyspieszany ani skracany).
3. Płatne generowanie AI – tak, koszty w złotówkach (łącznie ok. 10 zł).
4. Aplikacja – makiety jak poprzednio (branding IleZaKm, dane przykładowe).
5. Hook A w głównym montażu; B i C jako osobne 4-sekundowe klipy.
6. Poziom „10 000 $”: kinowy grading, ziarno, motywowane przejścia, jedna dominująca animacja naraz.

## Stała forma CTA (do kolejnych filmów)
Karta z logo, „Zaobserwuj IleZaKm” (IleZaKm w cyjanie) i podpis „Motoryzacyjne ciekawostki i praktyczne porady dla kierowców.”
Bez symulacji kliknięcia i bez statystyk profilu. Kod: `appShot()` w `project/scenes.js`.

## Jak zbudować ponownie
```
cd project
TMPDIR=/ścieżka/tmp ./build_all.sh <lektor.mp3> ../export      # MASTER4K=0 pomija 4K, REUSE=1 używa gotowych renderów
node render.mjs --out kadry/ --stills 14.4,56.7 [--hook A|B|C] [--nocap] [--cover]
node render.mjs --out fragment.mp4 --from 46 --to 50          # podgląd tylko zmienionej sceny
```
Podgląd w przeglądarce: `project/index.html?t=36.4` (`s=2` daje 4K).
Wymagania: Node + Playwright (Chromium), ffmpeg, Python 3 + numpy.

## Pliki
- `project/core.js` – kadrowanie zdjęć i klipów, nagłówek usterki + tracker 01–05, oscylogram, napisy, typografia, ikony
- `project/scenes.js` – wszystkie sceny i oś czasu (`SHOTS`)
- `project/lib.js` – wspólne narzędzia (wspólne z poprzednimi filmami)
- `project/timings.json/.js` – słowa lektora (faster-whisper + korekta do scenariusza), luki, grupy napisów (`prep.py`)
- `project/waves.js` – obwiednie dźwięków usterek do synchronizacji grafiki
- `project/audio/faults.py` – synteza 5 dźwięków usterek → `audio/faults/*.wav`
- `project/audio/build_audio.py` – lektor z lukami, SFX, muzyka, miks −14 LUFS
- `project/assets/ai/` – zdjęcia i klipy AI; `assets/frames/` – klatki klipów (tworzone przy budowie)
- `CUT_LIST.md`, `CUE_SHEET.md`, `ZRODLA_I_LICENCJE.md`, `DECYZJE_I_QA.md`, beat table w `ETAP_1-2_...md`
- `export/` – gotowe pliki (poza repozytorium)

## Eksport
H.264 High, 20 Mb/s (max 25), Rec.709, 30 fps, AAC 320 kb/s 48 kHz, faststart. Master 2160×3840 60 Mb/s.
