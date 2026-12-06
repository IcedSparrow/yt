# PROJECT_NOTES — IleZaKm / „Czy Launch Control niszczy skrzynię biegów?”

## Aktualny etap
Etap 4 (montaż) i Etap 5 (2 rundy QA) zakończone. Pliki są w `export/` (poza gitem). **Czekamy na Twój odbiór z dźwiękiem.**
Zaakceptowane przez klienta: tabela montażowa, hook H3 jako główny, render w kodzie, logo granatowo-cyjanowe, brak muzyki, motion graphics zamiast ekranów aplikacji.

## Materiały wejściowe
- Lektor: ElevenLabs „Adam”, 88,61 s, mowa 0,00–88,34 s, oryginalnie −23 LUFS.
- Logo: `project/assets/logo_ilezakm.png` (1254×1254, aktualne).
- Referencja: poprzedni film IleZaKm (diesel vs benzyna) — tylko styl.
- Brak: twarz, ekrany aplikacji, muzyka.

## System wizualny IleZaKm (do kolejnych filmów)
| Rola | Wartość |
|---|---|
| Tło | `#09090B → #050506` + ciepły snop światła z góry, winieta |
| Akcent (moc, słowa kluczowe, aktywne słowo w napisach) | `#EDA63F` |
| Chłodny / normalnie / bezpiecznie | `#64A9DE` |
| Ostrzeżenie / koszty | `#E5484D` (oszczędnie) |
| Akt aplikacji | tło `#021624 → #01070D`, akcent `#2CC6EE`, żółty `#F7C21B` (z logo) |
| Panele | `rgba(20,22,26,.92)`, obrys 2 px `rgba(255,255,255,.09)`, promień 22–28 px |
| Nagłówki | Barlow Condensed ExtraBold 96–170 px, wejście maską od dołu (cubic-out ~0,35 s) |
| Napisy | Barlow Condensed Bold 74 px, linia bazowa y=1395; aktywne słowo w ramce akcentu, przyszłe szare `#6E737C`, max 3 słowa / ~19 znaków |
| Etykiety / chipy | Barlow Condensed SemiBold, wersaliki, odstęp liter 2,5 px, obrys 2 px, wypełnienie 12% |
| Dane / liczniki | JetBrains Mono Medium |
| Pasek postępu | y=148, 3 px, pomarańczowy (turkusowy w akcie aplikacji) |
| Linie techniczne | 3–4 px, `#D9DCE1`, rysowanie ścieżką (stroke reveal) |

## Struktura projektu
```
launch-control/
  ETAP_1-2_ANALIZA_I_BEAT_TABLE.md   analiza + tabela montażowa (zaakceptowana)
  CUT_LIST.md, MATERIALY_I_ZRODLA.md, DECYZJE_I_QA.md, PROJECT_NOTES.md
  project/
    film.js        wszystkie sceny = funkcja czasu (edytuj teksty/czasy tutaj)
    timings.json   znaczniki słów (ASR) + grupy napisów;  timings.js = to samo dla przeglądarki
    script.txt     scenariusz (źródło pisowni napisów)
    index.html     podgląd: otwórz index.html?t=23.5 w Chrome, aby zobaczyć klatkę
    render.mjs     render klatek (Playwright/Chromium → FFmpeg), --s 2 = 4K
    audio/sfx.py   syntezowane SFX;  audio/mix.py  miks + głośność
    make_srt.py    napisy SRT
    build_all.sh   buduje wszystkie wersje: ./build_all.sh lektor.mp3 ../export
    fonts/ assets/
  export/          gotowe pliki (nie w gicie)
```
Szablon dla kolejnych filmów: skopiuj `project/`, podmień `script.txt`, lektora i `timings.json`, a w `film.js` zbuduj sceny z gotowych klocków (`mtext`, `chip`, `panel`, `tach`, `odometer`, `icon`, `drivetrain`, `captions`).

## Parametry eksportu
H.264 High, 1080×1920, 30 fps (jak referencja), ~20 Mb/s, BT.709, AAC 320 kb/s 48 kHz, faststart. Master 2160×3840 ~60 Mb/s.
Audio: −14,3 LUFS integrated, −1,8 dBTP.
