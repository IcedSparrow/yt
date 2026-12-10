# CUT LIST – „Jak działa silnik diesla” (IleZaKm)

Format 1080×1920, 30 kl./s, 87,55 s. Cięcie 0,39 s po ostatnim słowie (koniec lektora: 87,16 s).
Wszystkie czasy pochodzą z `project/timings.json` (słowa lektora, wyrównane do scenariusza).
Lista do ponownego użycia: każda scena to blok w `project/film.js`. Przy nowym temacie zmieniasz treść, a struktura zostaje.

| # | Czas (s) | Scena | Kamera (`CAMK`) | Co się rusza (jedna rzecz naraz) | Elementy do ponownego użycia |
|---|---|---|---|---|---|
| 1 | 0,00–4,15 | HOOK A „BEZ ISKRY?” | – | iskra świecy → przekreślenie (1,50) → wyjazd w górę | `hookA`, `sparkPlug` |
| 2 | 3,80–9,15 | Rysowanie modelu i tytuł „SILNIK DIESLA” | INTRO | kreślenie linii → tytuł (5,9) → 4 etykiety wpisują się (6,9 / 7,3 / 7,7 / 8,1) | `engine(k)`, `callout`, `typeLabel` |
| 3 | 9,05–17,8 | KROK 1/4 SSANIE | INTRO→FULL→INJ→FULL | pigułka → tłok w dół, zawór ssący (niebieski) → strumień powietrza → zoom „0 kropli paliwa” | `stepPill`, `gas` (`fill`) |
| 4 | 17,6–29,2 | KROK 2/4 SPRĘŻANIE | FULL→COMPACT | zawór zamyka → tłok w górę → karta: „do 20×” (licznik z geometrii) → zmiana koloru → „500°C+” | `compCard` |
| 5 | 29,1–42,1 | KROK 3/4 PRACA | INJ (zoom) → FULL → CRANK | wtryskiwacz (żółty) → mgiełka (32,88) → SAMOZAPŁON (36,16, rozbłysk + push kamery) → strzałki ciśnienia → tłok w dół → obrót wału | `drawGas` (`mist`, `flash`), strzałki |
| 6 | 42,1–47,5 | KROK 4/4 WYDECH | FULL | zawór wydechowy → spaliny (szare) wypychane | `gas` (`out`, `grey`) |
| 7 | 47,5–51,6 | Pętla cyklu → „~400 CYKLI / MIN” | COMPACT | kropka obiega pętlę 1→4 → licznik + przypis „1 cykl = 2 obroty wału” | `cycleCard` |
| 8 | 51,3–57,4 | Świeca żarowa | GLOW → karta pełnoekranowa | świeca w modelu → karta: brak iskry → szron „ZIMNY START” → rozżarzenie | `glowScene`, `glowPlugBig`, `frost` |
| 9 | 57,2–63,8 | Podsumowanie | FULL→COMPACT | silnik pracuje → „TAK DZIAŁA DIESEL” → 3 karty po kolei (59,62 / 60,82 / 62,14) | `summaryCards` |
| 10 | 63,75–67,6 | Komentarz | – | „A TY?” → wpisuje DIESEL → kasuje → wpisuje BENZYNA → wyślij (66,7) | `commentScene` |
| 11 | 67,4–71,0 | Aplikacja: logo | – | zmiana tła na petrol → logo → „DARMOWA APLIKACJA” → „Ile Za Kilometr” | `appScene` |
| 12 | 70,7–81,45 | Telefon: 5 makiet | – | Spalanie (71,26) → Tankowania (73,0) → Koszty (74,38) → Wydatki (76,52) → Przypomnienia (77,58: przegląd / OC / olej) | `phoneFrame`, `screen*` |
| 13 | 81,15–87,55 | Zaobserwuj | – | karta profilu → klik (81,95) → „OBSERWUJESZ” → tagi: CIEKAWOSTKI / PORADY / DLA KIEROWCÓW | koniec `appScene` |

## Stałe układu

- Model w świecie: głowica y 330–520, cylinder x 370–710, wał (540, 1245), r = 190, korbowód 420. Kąt wału jest funkcją czasu (`THK`).
- Strefa kart: y 1075–1305. Napisy: linia bazowa y = 1405 (nad dolnymi 20%, z dala od prawej krawędzi).
- Pigułka kroku: y 186–238. Pasek postępu: y = 148.
- Etykiety nie podchodzą bliżej niż 80 px do krawędzi (`callout` sam je przesuwa).

## Wersje (eksport)

| Plik | Zawartość |
|---|---|
| `Diesel_IleZaKm_FINAL_1080x1920.mp4` | lektor + SFX (wersja główna) |
| `Diesel_IleZaKm_FINAL_z_muzyka_1080x1920.mp4` | lektor + SFX + cichy oryginalny podkład |
| `Diesel_IleZaKm_bez_SFX_1080x1920.mp4` | sam lektor (picture lock) |
| `Diesel_IleZaKm_bez_napisow_1080x1920.mp4` | bez napisów, z SFX |
| `Diesel_IleZaKm_MASTER_2160x3840.mp4` | master 4K |
| `hooki/Hook_A/B/C.mp4` | 4-sekundowe alternatywne otwarcia |
| `okladki/*.png` | 3 okładki |
| `Diesel_IleZaKm.srt` | napisy (te same grupy co na ekranie) |
