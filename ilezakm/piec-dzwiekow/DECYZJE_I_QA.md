# DECYZJE I QA – „5 dźwięków samochodu”

## Decyzje
| # | Decyzja | Powód |
|---|---|---|
| D1 | Film bez twarzy; nagłówek usterki u góry, obraz w środku, napisy niżej | Twoja odpowiedź nr 1 – wzór przysłanego filmu (tylko układ) |
| D2 | 5 luk po 1,0 s w lektorze na dźwięki usterek | Twoja odpowiedź nr 2; głos nie jest przyspieszany ani cięty w środku zdań |
| D3 | Zdjęcia i klipy AI tylko do ujęć „kinowych”; przekroje techniczne w kodzie | Poprawność techniczna (łożysko, przegub w płaszczyźnie dwusiecznej, pasek osprzętu z napinaczem na zewnątrz pętli) |
| D4 | Klip AI z parą odrzucony; zamiast niego zdjęcie + para w kodzie | Klip pokazywał rozpoznawalny model i znaczek marki oraz błysk przypominający ogień |
| D5 | Kadr komory silnika zbliżony tak, by nie było widać grilla | Grill przypominał konkretną markę |
| D6 | Dźwięki usterek syntezowane; panel „PRZYKŁADOWY DŹWIĘK · WIZUALIZACJA POGLĄDOWA” | Nie przedstawiamy ich jako nagrań prawdziwych awarii ani jako diagnozy |
| D7 | Etykiety „MOŻLIWE ZUŻYCIE …”, „MOŻLIWY WYCIEK …”, „MOŻLIWY SKUTEK PRZEGRZANIA” | Zgodnie z lektorem („może oznaczać”, „prawdopodobnie”) – jeden dźwięk nie przesądza o usterce |
| D8 | Brak kwot; jedyny koszt to „NAWET TYSIĄCE ZŁOTYCH” (słowa lektora) i „KOSZTOWNY REMONT SILNIKA” | Brief: bez wymyślonych kwot napraw |
| D9 | Wskaźnik temperatury bez liczb (tylko C–H i czerwone pole) | Brief: bez wymyślonych temperatur |
| D10 | Dopisek „TO NIE PASEK ROZRZĄDU” | Brief: nie mylić paska osprzętu z rozrządem |
| D11 | Karty bezpieczeństwa: słowa pojawiają się razem z lektorem; brak obrazu odkręcania korka (ikona korka przekreślona) | Brief |
| D12 | Czerwień tylko: miejsce wycieku, czerwone pole wskaźnika, karta 03, koszt remontu, przekreślony głośnik | „Czerwień oszczędnie” |
| D13 | Makieta „Naprawy” (bez kwot) jako pierwsza funkcja; pozostałe ekrany jak w filmie o dieslu | Twoja odpowiedź nr 4; brak ocen, pobrań i opinii |
| D14 | CTA bez przycisku i bez symulowanego kliknięcia | Brief: nie symulować interakcji ani statystyk profilu |
| D15 | Hooki B i C: ten sam dźwięk co w filmie (pierwsze 4 s), inna grafika | Każdy hook to osobny klip 4 s |
| D16 | Muzyka i SFX własne (synteza) | Brak ryzyka licencyjnego / Content ID |

## QA – runda 1 (techniczna)
| # | Sprawdzenie | Wynik |
|---|---|---|
| 1 | Rozdzielczość / fps / liczba klatek | 1080×1920, 30 fps, 2759 klatek = 91,97 s ✔ |
| 2 | Kodek | H.264 High, 20 Mb/s, Rec.709, AAC 320 kb/s 48 kHz, faststart ✔ |
| 3 | Głośność | −14,3 LUFS, szczyt −1,8 dBFS (true peak przez oversampling 4×) we wszystkich wersjach ✔ |
| 4 | Synchronizacja lektora (początek / środek / koniec) | Pierwszy 0,00 s · Czwarty −0,07 s · Pamiętaj −0,12 s · Zaobserwuj −0,04 s (różnica wynika z detekcji początku, nie z przesunięcia) ✔ |
| 5 | Luki na dźwięki | 5 × 1,0 s, w lektorze pełna cisza; dźwięk usterki startuje 0,08 s przed luką, grafika z tej samej obwiedni ✔ |
| 6 | Koniec | ostatnie słowo 1:31,46, koniec 1:31,98 (ogon 0,5 s) ✔ |
| 7 | Napisy | 93 grupy, max 3 słowa, y=1405; poza dolnymi 20% (y>1536) i strefą przycisków ✔ |
| 8 | **Błąd:** przy przenikaniach prześwitywały duże napisy poprzedniej sceny (0:22 „TARCZE”, 1:03 „GORĄCEGO KORKA”, 1:06 karta kosztu, 1:10 „GŁOŚNIEJSZE RADIO”) | **Poprawione** – napisy znikają przed przejściem; ponowny render |

## QA – runda 2 (estetyka / storytelling / motion / dźwięk / aplikacja)
| # | Sprawdzenie | Wynik |
|---|---|---|
| 1 | Pierwsza klatka bez dźwięku | „5 DŹWIĘKÓW, KTÓRYCH NIE WOLNO IGNOROWAĆ” + auto widoczne od klatki 0 ✔ |
| 2 | Zmiana układu co 2–3 s | 21 ujęć + nakładki (prędkościomierz, zakręt, karty, oscylogram) ✔ |
| 3 | Jedna dominująca animacja naraz | sprawdzone na klatkach przejść; brak shake / glitch / bounce ✔ |
| 4 | Przejścia motywowane | tarcza → przekrój (maska od tarczy), koło → łożysko (od środka koła), koło zewnętrzne → przegub, najazd w komorę → pasek, koło wału → schemat ✔ |
| 5 | Specjalna typografia | 5 DŹWIĘKÓW, METALICZNY PISK (połysk), KLOCKI HAMULCOWE, ŁOŻYSKO KOŁA, CYKANIE (litery w rytmie), PRZEGUB, PASEK OSPRZĘTU (bieżący pasek), NAPINACZ, WYCIEK PŁYNU (wypełnianie), PRZEGRZANIE SILNIKA (ciepło od dołu), NIE ODKRĘCAJ GORĄCEGO KORKA, TYSIĄCE ZŁOTYCH, ILEZAKM ✔ |
| 6 | Dźwięk | usterki ok. 5 dB pod mową (słyszalne, nie krzykliwe), muzyka −14 dB pod głosem, schodzi pod usterki; radio: muzyka rośnie, buczenie zostaje ✔ |
| 7 | Aplikacja | funkcje zgodne z lektorem i w jego tempie; „Makieta poglądowa · dane przykładowe”; brak ocen / pobrań / opinii ✔ |
| 8 | Merytoryka | brak błędów (fact-check w etapie 1); dodano tylko neutralne objaśnienia (wskaźnik zużycia klocków, obciążenie na zakręcie, przegub w płaszczyźnie dwusiecznej) ✔ |
