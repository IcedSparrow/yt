# Decyzje kreatywne podjęte bez osobnej zgody + kontrola jakości

## Decyzje (w ramach zaakceptowanego kierunku)
1. **Bez Twojej twarzy, bez muzyki** — zgodnie z materiałami i Twoją odpowiedzią.
2. **Zamiast ekranów aplikacji (których nie ma)** — karty funkcji z ikonami narysowanymi w kodzie. Nie udają interfejsu aplikacji: to lista korzyści, nie zrzut ekranu. Brak makiety telefonu, brak badge’y sklepów, brak ocen i liczby pobrań.
3. **Licznik zł/km „? zł / km”** w moście do aplikacji — nawiązuje do nazwy „Ile Za Kilometr” i łuku z logo; nie pokazuje żadnej wartości.
4. **Kwoty zamaskowane** na rachunku; pieczątka „KILKA TYSIĘCY ZŁ” = słowa lektora.
5. **Panel licznika startów** z etykietą „PRZYKŁADOWA WIZUALIZACJA”; liczby na nim to animacja, nie odczyt.
6. **Chip „SPRZĘGŁA · SKRZYNIA DSG”** i przypis „* wersje wyposażone w Launch Control” przy Golfie GTI/R (merytoryka, uwaga M1).
7. **Generyczna sylwetka hatchbacka** (bez logo i znaków VW) zamiast zdjęć Golfa — brak licencjonowanych zdjęć.
8. **Schemat napędu: silnik poprzecznie + napęd na przód** (jak w Golfie GTI). Golf R ma napęd 4×4; schemat ma charakter poglądowy i nie jest podpisany konkretnym modelem.
9. **Napisy dolne ukryte** tam, gdzie typografia sceny sama jest dokładnym zapisem słów (hook 0–2,4 s, „I teraz najciekawsze”, morał 61–66 s, „Ile naprawdę kosztuje…” 66–70 s) — żeby nie dublować tego samego tekstu.
10. **Nagłówki będące parafrazą** (nie słowami lektora): „KUPUJESZ UŻYWANE?”, „SPRAWDŹ PRZED ZAKUPEM”, „ZYSKUJESZ / MECHANIKA PŁACI”, „SZYBSZE ZUŻYCIE”, „OGROMNE OBCIĄŻENIE”, „PO WIĘCEJ CIEKAWOSTEK”, „SPRAWDŹ, ILE NAPRAWDĘ KOSZTUJE CIĘ TWÓJ SAMOCHÓD” (Twoje CTA nr 1).
11. **Podpis profilu** „Motoryzacyjne ciekawostki i porady” — przejęty z karty profilu w Twoim poprzednim filmie. Bez @handle (nie wiem, czy jest taki sam na każdej platformie).
12. **Font Barlow Condensed** (OFL) — najbliższy krojowi z poprzedniego filmu.
13. **Głośność**: lektor wzmocniony do −14,3 LUFS, limiter true-peak, bez EQ, kompresji i odszumiania. Plik był czysty. SFX ~12–20 dB pod głosem, automatycznie ściszane w trakcie mowy.
14. **Koniec**: 88,85 s, czyli 0,5 s po ostatnim słowie, bez planszy końcowej.

## Kontrola jakości

### Runda 1 — technika (synchronizacja, kadr, napisy, dźwięk)
| Problem | Poprawka |
|---|---|
| Chip „LAUNCH CONTROL” nachodził na mini-obrotomierz w karcie obciążenia | Chipy w jednym rzędzie nagłówka, obrotomierz niżej i mniejszy |
| Nagłówek „RACHUNEK” dublował nagłówek karty rachunku | Usunięty; „KILKA SEKUND” zostaje nad rachunkiem (kontrast sekundy ↔ tysiące) |
| Układ napędowy za mały, dużo pustego miejsca | Skala 0,9 → 1,0, przesunięcie kadru niżej |
| Ikony części na wadze za małe | Powiększone o 35% |
| Chipy „CZĘSTE” i „AGRESYWNE STARTY” stykały się | Rozsunięte |
| Ramka aktywnego słowa w napisach dotykała sąsiednich słów | Odstęp między słowami 0,26 → 0,36 wysokości fontu |
| „OBSERWUJESZ ✓” — ptaszek nachodził na tekst | Przesunięty |
| Pusta klatka ~0,4 s przed częścią o aplikacji (66,0 s) | „SPRAWDŹ” i licznik zł/km wchodzą od 66,3 s |
| Lektor na −23 LUFS, piki −0,7 dBTP | Wzmocnienie + limiter true-peak, wynik −14,3 LUFS / −1,8 dBTP |
| SFX za ciche (−30 dB pod głosem) | +6 dB, nadal z duckingiem pod mową |
| Synchronizacja słów | 190/190 słów dopasowanych do scenariusza; słowa kluczowe animowane na czasach słów z ASR |

### Runda 2 — tempo, storytelling, estetyka, marka
- Każda scena zaczyna się najpóźniej na słowie, które ilustruje.
- Najdłuższy statyczny moment ma ~2 s, a w każdym bicie coś się zmienia.
- Kolory: pomarańcz = moc i moment, błękit = normalnie/bezpiecznie, czerwień tylko przy kosztach, przeciążeniu i zużyciu. Turkus i żółty z logo tylko w części o aplikacji.
- Jeden dominujący ruch naraz. Jedyne „mocne” akcenty: fala momentu (21,9 s), „OGROMNY” (23,2 s), „TYSIĄCE ZŁOTYCH” (64,3 s).
- Brak glitchy, RGB, ziarna i flar. Glow tylko na wskazówce, fali momentu i logo.
- Strefy bezpieczne: napisy na wys. ~1330–1420 px (powyżej dolnych 20% = 1536 px), szerokość max ~820 px, środek kadru (poza prawym pasem przycisków).

## Ograniczenia, o których musisz wiedzieć
- **Nie oglądałem filmu w czasie rzeczywistym z dźwiękiem** — QA zrobiłem na klatkach i pomiarach audio. Synchronizację wizualną sprawdzałem względem znaczników słów. **Obejrzyj z dźwiękiem przed publikacją.**
- **Brak edytowalnego projektu Premiere/CapCut.** Projektem jest kod (`project/`), który renderuje film deterministycznie i daje się edytować (teksty, czasy, kolory).
