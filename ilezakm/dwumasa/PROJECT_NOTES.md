# PROJECT_NOTES – „Stuka Ci dwumasa?” (IleZaKm, projekt 4)

## Pliki
| Ścieżka | Co to |
|---|---|
| `project/assets/vo.mp3` | Lektor ElevenLabs (Adam), 144,85 s – użyty bez cięć |
| `ref/referencja.mp4` | Referencja struktury (cudzy film, **nie w repo**, tylko lokalnie) |
| `project/asr_raw.json`, `prep.py`, `timings.json/js` | Transkrypcja z czasami słów → słowa ze skryptu + grupy napisów |
| `project/lib.js` | Branding, easing, typografia, karty, pigułki, ikony |
| `project/art.js` | Grafiki 2.5D: koło dwumasowe/jednomasowe, układ napędowy, zegar, kontrolka biegu, pedał, telefon |
| `project/scenes.js` | 22 sceny, nagłówki, tracker „WRÓG”, napisy, przejścia, punch-in |
| `project/render.mjs` | Render Chromium → FFmpeg (4 procesy) |
| `project/audio/build_audio.py` | Lektor −14 LUFS + muzyka (synteza) + SFX (wersja 2) |
| `project/build_all.sh` | Pełny build wszystkich wersji |
| `style_frames/klatki_*.jpg` | Etap 3: klatki kluczowe obok referencji |
| `export/` | Gotowe pliki (nie w repo) |

## Branding (z briefu)
- **Tło i karty:** tło #0E0F12; karty #1A1D23, ramka 1–1,5 px #2A2E36, promień 24 px.
- **Akcenty:** główny #FF6A1A, drugi #2ED3A0 (OK / oszczędność), ostrzeżenie #FF3B3B (koszty, uszkodzenia).
- **Tekst:** #F5F5F7, wyciszony #8A8F98.
- **Fonty (OFL):**
  - Montserrat ExtraBold (800) – duże słowa;
  - Inter SemiBold (600) – napisy;
  - JetBrains Mono Medium – etykiety i liczby.
- **Uchwyt:** @IleZaKm.

## Ustawienia
- **Obraz:** 1080×1920, 30 kl./s, x264 CRF 10 (master), AAC 320 kb/s, 48 kHz.
- **Napisy:**
  - Inter 600, 58 px, linia bazowa y = 1420 (dolne 20% zaczyna się od 1536);
  - 2–4 słowa, nazwa „Ile Za Kilometr” nie jest dzielona.
- **Strefy kadru:**
  - nagłówek y 150–400, lewy margines 80 px;
  - grafiki y 450–1300;
  - prawy margines ≥ 80 px, przy dolnej połowie ≥ 110 px.
- **Ruch:** tylko ease in/out (cubic), bez odbić; przejście scen to przenikanie z rozmyciem 0,45 s.
- **Punch-in** (+6%): „cztery i pół tysiąca”, „największy wróg”, „zredukuj bieg”, „Zapamiętaj”.
- **Audio:**
  - lektor bez zmian (fade 10 ms, wzmocnienie);
  - muzyka ok. 17 dB pod głosem z duckingiem;
  - SFX tylko w wersji 2;
  - −14 LUFS, true peak ≤ −1,5 dBFS (limiter 4× oversampling).

## Etapy
| Runda | Stan |
|---|---|
| Etap 1–2 | Analiza + tabela beatów – zaakceptowane (odpowiedzi: bez twarzy, wzór z referencji; aplikacja jak poprzednio; dopisek „przykładowy koszt” w zł) |
| Etap 3 | Klatki kluczowe obok referencji – zaakceptowane |
| Etap 4 | Render całości + 2 przejścia kontrolne – patrz `DECYZJE_I_QA.md` |
