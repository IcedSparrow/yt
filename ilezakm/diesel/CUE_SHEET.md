# CUE SHEET – dźwięk („Jak działa silnik diesla”)

Wszystkie dźwięki są syntezowane w `project/audio/sfx.py` (bez zewnętrznych licencji, bez sampli z sieci).
Poziomy podane przed miksem. SFX: +14 dB i ducking −55% pod głosem. Miks wynikowy: −14,4 LUFS, szczyt −1,8 dBTP.

## Lektor
| Element | Ustawienie |
|---|---|
| Plik | ElevenLabs „Adam”, 87,33 s, użyty bez zmian (bez EQ, bez kompresji, bez cięć) |
| Obróbka | tylko fade 10 ms na początku i końcu oraz wzmocnienie do −14 LUFS; limiter true-peak łapie tylko szczyty |
| Synchronizacja | sprawdzona na początku (iskry 1,58), w środku (samoczynnie 36,16) i na końcu (kierowców 86,64–87,16) |

## SFX (jeden dźwięk na animację)
| Czas (s) | Dźwięk | Animacja |
|---|---|---|
| 0,00–1,60 | trzaski iskry | iskra świecy (hook A, C) |
| 1,45 | miękki swoosh | przekreślenie świecy |
| 4,45 | długi swoosh | kreślenie modelu |
| 5,85 | swoosh | tytuł „SILNIK DIESLA” |
| 6,90 / 7,30 / 7,70 / 8,10 | lekki tik | etykiety: zawór ssący, wydechowy, tłok, wał |
| 9,05 / 17,63 / 29,07 / 42,13 | swoosh + tik | pigułki KROK 1–4 |
| 11,60–15,50 | cichy syk | napływ powietrza |
| 12,48 | tik | etykieta „ZAWÓR SSĄCY” |
| 15,75 / 17,30 | swoosh tam / z powrotem | zoom do wtryskiwacza |
| 16,48 | tik | przekreślenie kropli |
| 21,40–24,90 | narastający ton | sprężanie |
| 22,85 | swoosh | karta liczników |
| 25,00 | cichy niski akcent | „dwudziestokrotnie” |
| 27,00 | krótki ton | licznik temperatury |
| 27,62 | cichy niski akcent | „pięćset” |
| 29,30 | swoosh | zoom do wtryskiwacza |
| 31,74 | tik | etykieta „WTRYSKIWACZ” |
| 32,88 | syk (zanikający) | mgiełka paliwa |
| **36,16** | **stłumione uderzenie** | **SAMOZAPŁON** |
| 37,68 | tik | „CIŚNIENIE” |
| 39,50 / 40,44 | swoosh | kamera na wał / obrót wału |
| 44,52 | tik | zawór wydechowy |
| 46,20 | syk | spaliny |
| 47,45 | swoosh | karta pętli |
| 49,85 | tik + stłumiony rytm pracy | licznik cykli / praca ciągła |
| 51,30 / 52,85 | swoosh | zoom na świecę / karta świecy |
| 53,50 | tik | przekreślenie iskry |
| 55,94 | krótki ton | rozżarzenie świecy |
| 57,05 / 57,40 | swoosh + rytm pracy | powrót do modelu |
| 59,62 / 60,82 / 62,14 | tik | 3 karty podsumowania |
| 63,40 | swoosh | wyjście |
| 64,42–65,42 | klawisze (6 + 6 kasowania + 7) | pisanie DIESEL → BENZYNA |
| 66,70 | klik | wyślij |
| 67,50 / 68,10 | swoosh + delikatny ding | logo aplikacji |
| 70,60 | swoosh | wejście telefonu |
| 72,70 / 74,08 / 76,22 / 77,28 | klik | przełączenie ekranów |
| 78,15 / 79,20 / 80,10 | cichy ding | przypomnienia: przegląd / OC / olej |
| 81,10 | swoosh | wyjście telefonu |
| **81,46** | **niskie uderzenie** | **„Zaobserwuj”** |
| 81,95 | klik | przycisk „Obserwuj” |

## Muzyka (tylko w wersji `FINAL_z_muzyka`)
Oryginalny, syntezowany podkład: 96 BPM, Dm – B♭ – F – C, miękki pad i cichy puls ósemek.
| Czas (s) | Zmiana |
|---|---|
| 0,0–3,9 | cisza (hook) |
| 3,9–4,6 | wejście pada |
| 9,0–10,0 | wejście pulsu |
| 35,9–37,4 | przygaszenie na samozapłon (puls milknie) |
| 67,4–68,2 | lekkie rozjaśnienie (część o aplikacji) |
| 86,2–87,55 | wyciszenie do końca |

Poziom: około 15 dB pod lektorem, dodatkowo ok. −5 dB duckingu, gdy lektor mówi.
