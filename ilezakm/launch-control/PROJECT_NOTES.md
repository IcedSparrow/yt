# PROJECT_NOTES — IleZaKm / Launch Control

## Aktualny etap
Etap 1 (analiza) i Etap 2 (beat table) gotowe → **czekamy na akceptację klienta**. Brak montażu i renderów.

## Materiały
- Referencja struktury + efektów: poprzedni film IleZaKm (diesel vs benzyna), 1080×1920, 30 fps, 94,7 s.
- Lektor: ElevenLabs „Adam”, 88,6 s, 44,1 kHz mono, −23 LUFS, TP −0,7 dBTP; mowa 0,00–88,44 s.
- Ikona aplikacji (zielona) — niespójna z logo w referencji (granatowo-cyjanowa) → do wyjaśnienia.
- Hook tekstowy klienta: IMG_4956.
- Brak: nagrania z kamery, screenów aplikacji, przebitek, muzyki, fontu.

## System wizualny (propozycja)
Tło #08090B + ciepły snop światła; akcent #EDA63F; chłodny #64A9DE; ostrzeżenie #E5484D; panele #14161A, r=28, obrys 1 px #FFFFFF14; akt aplikacji #001320→#013149, akcenty ikony #24B09B / #FEDA4A. Font: krój condensed z referencji (do dostarczenia) lub Inter Display; liczby diagnostyczne: JetBrains Mono.

## Struktura projektu (planowana)
```
ilezakm/
  launch-control/
    ETAP_1-2_ANALIZA_I_BEAT_TABLE.md
    PROJECT_NOTES.md
    timings.json        (etap 4)
    scenes/             (etap 3–4, kod scen)
    audio/              (etap 4)
    export/             (etap 4, poza gitem)
```

## Decyzje podjęte bez zgody klienta
- Plik .mov potraktowany jako referencja (to nie jest surowe nagranie).
- Timing oparty na detekcji pauz w lektorze (ASR zablokowany przez sieć).
- Pauzy lektora (0,2–0,5 s) zostawione bez skracania.

## Poprawki QA
— (jeszcze brak)
