# IleZaKm — „Jak działa silnik diesla”
## Etap 1 (analiza) + Etap 2 (tabela beatów). Czeka na Twoje OK.

Nic nie zostało jeszcze wyrenderowane.

---

## 1. Materiały (co z czego biorę)

| Plik | Co to jest | Co biorę | Czego nie biorę |
|---|---|---|---|
| `SnapInsta…mp4` (720×1280, 55 s, 30 fps) | **REFERENCJA STRUKTURY + EFEKTÓW.** Cudzy film: fotorealistyczny przekrój 3D jednego cylindra z cząsteczkami, cały film na tym jednym modelu, bez twardych cięć. | **Jeden model przez cały film**, kamera przesuwa się po nim i robi zbliżenia. **Pigułka kroku u góry** („① SSANIE”). **Liczniki na żywo** podczas sprężania (krotność, potem temperatura). **Kolor cząsteczek:** niebieskie → pomarańczowe → szare. **Tempo:** zmiana co ~2 s. | Ich modelu, wyglądu, tekstów i wartości (np. „570°C”). Ich napisów: 1 słowo na środku, **na** silniku. To łamie Twoją zasadę 5, więc nie kopiuję. |
| Lektor `ElevenLabs…2026-12-10…mp3` | Jedyna ścieżka narracji | Używam bez zmian. 87,3 s, mowa 0,00–87,16 s. **Zgadza się ze skryptem słowo w słowo** (sprawdzone rozpoznawaniem mowy). | — |
| Ikona (zielona, kreskówkowe auto) | ⚠ Patrz pytanie 2 | — | — |
| Karta hooka („SEKRET SILNIKA DIESLA / ZERO ISKRY. / PONAD 500°C! / Jak to właściwie działa?”) | Twoja propozycja tekstu | Treść jako podstawa hooka B | Czerwonego dla 500°C: wg Twojej legendy kolorów ciepło = pomarańcz |

**Brak:** nagrania z twarzą, Twoich zdjęć (pole „[lista zdjęć]” zostało niewypełnione), zrzutów ekranu aplikacji, decyzji o muzyce (pole też niewypełnione).
→ Film będzie w całości z animacji i lektora: Twój wariant „bez nagrania z twarzą”. Zasady dotyczące twarzy, kadrowania głowy i gradingu skóry w tym filmie nie mają zastosowania.

### Szczera uwaga o poprzeczce
Referencja to **render 3D z fotorealistycznymi materiałami i światłem wolumetrycznym**. Twoje notatki (ważniejsze od referencji) proszą o **blueprint: cienkie, precyzyjne linie na ciemnym tle**, i to robię. To inny gatunek wizualny niż referencja, nie jej tańsza kopia. Fotorealistycznego 3D tym zestawem narzędzi nie zrobię. Nie mam też Higgsfielda ani innego generatora wideo, który narysowałby poprawny mechanicznie przekrój (zawory i korbowód w generowanym wideo prawie zawsze są błędne).

---

## 2. Merytoryka: sprawdziłem skrypt

| # | Fragment | Ocena | Co robię w animacji |
|---|---|---|---|
| M1 | „objętość zmniejsza się **nawet dwudziestokrotnie**” | Poprawne. Stopień sprężania diesla to zwykle ok. 15–22:1. | Licznik jedzie do **„do 20×”**, bez sugerowania, że każdy diesel ma 20:1. |
| M2 | „Temperatura **przekracza 500°C**” | Poprawne (realnie zwykle więcej). | Licznik do **„500°C+”**, bez wymyślonej wartości końcowej. |
| M3 | Wtrysk w „kroku trzecim – praca” | Uproszczenie: wtrysk zaczyna się tuż **przed** górnym martwym punktem, pod koniec sprężania. | Mgiełka pojawia się, gdy tłok jest na samej górze, a w dół rusza dopiero po zapłonie. Tak będzie fizycznie poprawnie i zgodnie ze słowami. |
| M4 | „Setki razy na minutę” | Poprawne, ale **1 cykl = 2 obroty wału**. Na biegu jałowym (~800 obr/min) to ~400 cykli/min w każdym cylindrze. | Licznik pokazuje **CYKLE / MIN** (nie obroty), wjeżdża w „setki”. Mały dopisek „1 cykl = 2 obroty wału”. Bez tego obrotomierz wprowadzałby w błąd. |
| M5 | Świece żarowe „pomagają przede wszystkim uruchomić zimny silnik” | Poprawne („przede wszystkim”: działają też chwilę po starcie). | Świeca żarzy się, szron znika. |
| M6 | „cylinder zasysa samo powietrze” | Poprawne dla diesla z wtryskiem bezpośrednim. | Tylko niebieskie cząsteczki. |

**Model jest mechanicznie poprawny.** Tłok porusza się zgodnie z kinematyką korbowodu, a zawory otwierają się w odpowiednich fazach obrotu wału. Tłok ma komorę w denku (kształt typowy dla diesla). Wtryskiwacz jest centralnie, świeca żarowa obok, pod kątem.

---

## 3. System wizualny (Twój branding z tej wiadomości)

| Rola | Wartość |
|---|---|
| Tło | grafit `#0E1013` + delikatny snop światła (studio) |
| Panele / karty | `#171A1F`, obramowanie 1 px `#2A2F36`, promień 16 px, miękki cień |
| Linie blueprintu | 1,5–3 px, `#C9D2DC`, linie pomocnicze `#2A2F36`, osie przerywane |
| Ciepło / ciśnienie / spalanie | `#FF7A1A` |
| Powietrze / zimno | `#3BA7FF` |
| Spaliny | szary `#8E97A3` |
| Tekst / przygaszony | `#FFFFFF` / `#8E97A3` |
| Duże słowa | **Montserrat ExtraBold** (darmowy font, pobiorę go) |
| Napisy | **Inter SemiBold** |
| Etykiety, liczniki, pigułka kroku | **JetBrains Mono** |

⚠ **To inny system niż w filmie o Launch Control** (tam: pomarańcz `#EDA63F` i Barlow Condensed). Skoro piszesz „używaj poniższych”, przyjmuję go od tego filmu jako nowy standard marki. Patrz pytanie 3.

### Kompozycja (bez twarzy, więc rotuję kadry na modelu, nie układy z kamerą)
- **K1 Cały cylinder:** model w górnych ~2/3 kadru (y 200–1250).
- **K2 Zbliżenie na głowicę:** zawory i wtryskiwacz.
- **K3 Zbliżenie na dół:** korbowód i wał.
- **K4 Karta:** pływająca karta (licznik, pętla, świeca żarowa) obok lub zamiast modelu.
- **K5 Pełny ekran grafiki:** hook, pole komentarza, telefon, ekran końcowy.

**Zawsze:** pigułka kroku u góry (y ≈ 190). Napisy w jednej pozycji: **y ≈ 1400, pod modelem**, nigdy na nim, powyżej dolnych 20% (granica y = 1536). Nic przy prawej krawędzi (margines ≥ 130 px).

---

## 4. Trzy hooki (0–4 s, ten sam lektor: „Ten silnik nie potrzebuje iskry, żeby zapalić paliwo! Jak to możliwe?”)

| Hook | Klatka 0 (czytelna bez dźwięku) | Jedna animacja |
|---|---|---|
| **A** (główny wg Twojego planu) | Świeca **zapłonowa** w blueprincie na środku + mała etykieta „ŚWIECA ZAPŁONOWA” | na „iskry” (1,58 s) pomarańczowa linia przekreśla świecę → „BEZ ISKRY?” (Montserrat, biały, „ISKRY” pomarańcz) |
| **B** (Twoja karta tekstu) | Przekrój cylindra, tłok na dole, nagłówek „ZERO ISKRY.” | tłok idzie w górę → licznik temperatury „500°C+” (pomarańcz) |
| **C** | Split: lewo BENZYNA (świeca, iskra), prawo DIESEL (wtryskiwacz, brak iskry) | iskra po lewej błyska raz, prawa strona zostaje ciemna → „Diesel nie potrzebuje iskry” |

---

## 5. TABELA BEATÓW

Czasy z lektora (rozpoznawanie mowy, dokładność ok. ±30 ms). Lektor idzie bez cięć: to plik TTS bez pomyłek i dubli, pauzy 0,2–0,5 s są naturalne. **Koniec filmu: 87,55 s** (0,4 s po słowie „kierowców”).
„Ref” to to, co w tym miejscu robi film referencyjny (czas w referencji).

| # | Czas | Kwestia | Kadr | Co na ekranie | Animacja (jedna naraz) | Napis / duże słowo | Ref |
|---|---|---|---|---|---|---|---|
| 1 | 0,00–3,22 | Ten silnik nie potrzebuje iskry, żeby zapalić paliwo! | K5 | **HOOK A:** świeca zapłonowa (blueprint) | na „iskry” 1,58 s przekreślenie pomarańczową linią (0,4 s) | **BEZ ISKRY?** w pełni widoczne od 1,5 s | 0:00 spalanie w cylindrze |
| 2 | 3,58–4,68 | Jak to możliwe? | K5 | świeca odsuwa się i gaśnie | jeden ruch: wyjazd w górę | napisy dolne | 0:04 „SILNIK DIESLA / jak to działa” |
| 3 | 5,16–8,82 | Zajrzyjmy do wnętrza diesla i zobaczmy, co dzieje się w cylindrze. | K1 | **przekrój cylindra** | kontur rysuje się cienką linią od głowicy do wału (5,2–8,0 s), etykiety części wpisują się po kolei | **DIESEL** (duże słowo nad modelem) na „diesla” | 0:06 model, kamera w dół |
| 4 | 9,20–10,96 | Krok pierwszy. Ssanie. | K1 | pigułka **① SSANIE** | pigułka wjeżdża (na „pierwszy”), reszta stoi | — | 0:08 pigułka u góry |
| 5 | 11,42–15,70 | Tłok opada, zawór się otwiera, a cylinder zasysa samo powietrze. | K1→K2 | tłok, zawór ssący | po kolei: tłok w dół (11,4) → zawór się otwiera, obrys podświetlony (12,5) → niebieskie cząsteczki wpływają (13,8) | **SAMO POWIETRZE** (etykieta przy cylindrze, niebieska) na 14,8 | 0:10–0:14 niebieskie cząsteczki |
| 6 | 16,14–17,34 | Ani kropli paliwa! | K2 | wtryskiwacz | kropla przy wtryskiwaczu przekreślona (jedna linia) | **0 PALIWA** (mono) | — |
| 7 | 17,78–19,60 | Krok drugi. Sprężanie. | K1 | pigułka **② SPRĘŻANIE** | podmiana pigułki | — | 0:16 |
| 8 | 20,08–22,68 | Zawory się zamykają, tłok wędruje w górę, | K1 | oba zawory, tłok | zawór ssący się zamyka (20,6) → tłok jedzie w górę (21,4–25,0), cząsteczki się zagęszczają | — | 0:18 |
| 9 | 22,84–26,06 | a objętość powietrza zmniejsza się nawet dwudziestokrotnie. | K2 + K4 | karta licznika | licznik **×1 → do 20×** (23,0–25,0), pełny „20×” widoczny przed słowem 25,02 | ★ zbliżenie 1: **DWUDZIESTOKROTNIE** | 0:18–0:26 „×2 … ×20” |
| 10 | 26,42–29,22 | Temperatura przekracza pięćset stopni Celsjusza! | K2 + K4 | ten sam licznik + termometr | **po kolei:** cząsteczki zmieniają kolor niebieski → pomarańczowy (26,4–27,4), dopiero potem licznik temp. do **500°C+** (27,4–27,6) | ★ zbliżenie 2: **500°C+** | 0:20–0:28 „102°C … 570°C” |
| 11 | 29,22–31,42 | Krok trzeci. Praca. | K2 | pigułka **③ PRACA** | podmiana pigułki | — | 0:30 |
| 12 | 31,74–34,92 | Wtryskiwacz rozpyla olej napędowy w drobną mgiełkę. | K2 (zbliżenie na wtryskiwacz) | wtryskiwacz | obrys wtryskiwacza się rysuje (31,7) → stożek mgiełki (32,9–34,3) | etykieta **WTRYSKIWACZ** | 0:28 „mgiełkę” |
| 13 | 35,26–37,10 | Paliwo zapala się samoczynnie, | K2 | komora spalania | **krótki, ciepły rozbłysk** (0,5 s, bez kreskówkowego wybuchu) na „samoczynnie” 36,16 | ★ zbliżenie 3: **SAMOZAPŁON** | 0:32 rozbłysk |
| 14 | 37,14–39,42 | a rosnące ciśnienie pcha tłok w dół. | K1 | tłok | strzałki ciśnienia (pomarańcz) → tłok w dół | **CIŚNIENIE** (etykieta) | 0:34 |
| 15 | 39,72–42,08 | Wał korbowy zamienia ten ruch w obroty. | K3 | korbowód + wał | obrys wału się podświetla → wał się obraca, strzałka obrotu | etykieta **WAŁ KORBOWY** | 0:36–0:38 wał |
| 16 | 42,28–44,08 | Krok czwarty. Wydech. | K1 | pigułka **④ WYDECH** | podmiana pigułki | — | 0:40 |
| 17 | 44,52–47,44 | Zawór wydechowy się otwiera, tłok wypycha spaliny | K2→K1 | zawór wydechowy | zawór się otwiera → szare cząsteczki wychodzą kanałem wydechowym | **SPALINY** (szara etykieta) | 0:42 szare cząsteczki |
| 18 | 47,44–49,80 | i cały cykl zaczyna się od nowa, | K4 | **pętla cyklu** 1→2→3→4 | kropka obiega pętlę raz | — | 0:46 |
| 19 | 50,08–51,40 | setki razy na minutę! | K1 + K4 | model pracuje w tempie, licznik | licznik **CYKLE / MIN** wjeżdża w setki, dopisek „1 cykl = 2 obroty wału” (M4) | **SETKI RAZY / MIN** | 0:48 „razy” |
| 20 | 51,78–52,72 | A świece żarowe? | K2 | świeca **żarowa** w modelu | obrys świecy się rysuje + etykieta | **ŚWIECA ŻAROWA** | — |
| 21 | 53,16–54,42 | Nie wytwarzają iskry! | K4 | karta świecy żarowej | przekreślona ikona iskry | **BEZ ISKRY** | — |
| 22 | 54,86–57,32 | Pomagają przede wszystkim uruchomić zimny silnik. | K4 | świeca + szron | po kolei: szron na karcie (54,9) → świeca żarzy się na pomarańczowo (55,9) → szron znika (56,5) | **ZIMNY START** (niebieski → pomarańcz po rozgrzaniu) | — |
| 23 | 57,32–59,40 | I właśnie tak działa diesel. | K1 (oddalenie) | cały cylinder | kamera odjeżdża do całości | — | 0:50 |
| 24 | 59,72–62,90 | Bez iskry, dzięki sprężaniu powietrza i wysokiej temperaturze! | K4 | 3 karty pod modelem | karty wchodzą po kolei na słowach: **BEZ ISKRY** (59,7) · **SPRĘŻANIE** (60,9) · **TEMPERATURA** (62,2) | karty = napis (bez dublowania) | 0:52 |
| 25 | 63,90–67,34 | A Ty? Wybierasz diesla czy benzynę? Napisz w komentarzu! | K5 | **pole komentarza** (generyczne, nie logo TikToka) | kursor wpisuje „DIESEL” (64,9), kasuje, wpisuje „BENZYNA” (65,4) | **DIESEL czy BENZYNA?** | — |
| 26 | 67,80–70,98 | Pobierz moją darmową aplikację mobilną Ile Za Kilometr. | K5 | mockup telefonu + logo | telefon wjeżdża (jeden ruch), na ekranie logo | **DARMOWA APLIKACJA · IleZaKm** | — |
| 27 | 71,26–74,04 | Monitoruj rzeczywiste spalanie, zapisuj tankowania, | K5 | ekrany w telefonie | ekran **SPALANIE** (71,3) → **TANKOWANIA** (73,0) | — | — |
| 28 | 74,38–76,34 | kontroluj koszty utrzymania samochodu, | K5 | telefon | ekran **KOSZTY** (74,4) | — | — |
| 29 | 76,52–81,04 | planuj wydatki i ustawiaj przypomnienia o przeglądzie, OC oraz wymianie oleju. | K5 | telefon | ekran **WYDATKI** (76,5) → **PRZYPOMNIENIA**, 3 powiadomienia po kolei: PRZEGLĄD (78,7) · OC (79,5) · OLEJ (80,2) | — | — |
| 30 | 81,46–87,16 | Zaobserwuj profil Ile Za Kilometr po więcej motoryzacyjnych ciekawostek i praktycznych porad dla kierowców! | K5 | **ekran końcowy:** logo IleZaKm + przycisk | przycisk **Zaobserwuj** kliknięty na „Zaobserwuj” (81,6) → „Obserwujesz ✓” | **Zaobserwuj IleZaKm** | — |
| — | 87,16–87,55 | koniec | — | — | cięcie 0,4 s po ostatnim słowie | — | — |

**Trzy zbliżenia** (zasada 7): „dwudziestokrotnie”, „500°C+”, „samoczynnie”. Czwarte opcjonalnie na hooku „bez iskry”.
**Rytm:** 30 beatów w 87,5 s, wewnątrz suwów 2–4 zmiany na beat. Coś się zmienia co ~2 s, zawsze jedna rzecz naraz.
**Napisy dolne:** Inter SemiBold, biały, 2–4 słowa. Słowo kluczowe jest **niebieskie** przy powietrzu i zimnie, **pomarańczowe** przy cieple i spalaniu, **szare** przy spalinach, w pozostałych miejscach pomarańczowe. Ukryte tam, gdzie duże słowo lub karta to dokładnie te same słowa (hook, karty podsumowania).

---

## 6. Assety, które zrobię (wszystkie wektorowo w kodzie)
1. Przekrój cylindra (blueprint): głowica, tłok z komorą, pierścienie, sworzeń, korbowód, wał z przeciwwagą, zawór ssący i wydechowy ze sprężynami, wtryskiwacz, świeca żarowa, kanały dolotu i wydechu. **Jeden model na cały film.**
2. Świeca zapłonowa (hook A i C)
3. Licznik sprężania i licznik temperatury
4. Mgiełka, rozbłysk samozapłonu, strzałki ciśnienia
5. Pętla cyklu i licznik cykli/min
6. Świeca żarowa + szron
7. Pole komentarza
8. Telefon z ekranami (patrz pytanie 4)
9. Ekran końcowy z logo i przyciskiem

Nic nie udaje zdjęcia, więc nie potrzebuję Twojej zgody z punktu „zanim zbudujesz obraz udający zdjęcie”.

---

## 7. Dźwięk (wg Twojej instrukcji)
- **Głos bez zmian barwy:** podniesienie do ok. −14 LUFS, fade’y 10 ms. Plik ma −22,8 LUFS i szczyt −0,2 dB, więc sama podbitka o ~9 dB przesteruje. **Potrzebny jest limiter szczytów** (jak w poprzednim filmie). Synchronizację sprawdzę na początku, w środku i na końcu.
- **Muzyka:** pole niewypełnione, domyślnie **bez muzyki** (jak poprzednio).
- **Efekty dźwiękowe:** po zablokowaniu obrazu, jako druga wersja, dokładnie wg Twojej listy (swoosh / tick / stuknięcie przy samozapłonie / klik telefonu / niskie uderzenie na „Zaobserwuj”).

---

## 8. Pytania (blokują etap 3)
1. **OK dla tabeli beatów** i hooka **A** jako głównego?
2. **Logo:** dołączyłeś znowu **zieloną** ikonę, a 6.12 napisałeś, że aktualne jest **granatowo-cyjanowe**. Którego użyć?
3. **Branding:** nowy system (`#FF7A1A`, `#3BA7FF`, Montserrat, Inter) zastępuje ten z filmu o Launch Control, czy zostawić stary dla spójności serii?
4. **Telefon:** podeślesz zrzuty ekranu aplikacji (spalanie, tankowania, koszty, wydatki, przypomnienia)? Jeśli nie, zrobię **czyste makiety w brandingu**, jak prosisz. Będą wtedy pokazywały przykładowe dane i nie będą prawdziwym interfejsem. Czy w notatkach i opisie mam to oznaczyć?
5. **Muzyka:** bez muzyki (domyślnie), czy chcesz podesłać utwór z prawami?
6. **Licznik „setki razy na minutę”:** OK dla „CYKLE / MIN” z dopiskiem „1 cykl = 2 obroty wału” (M4)?
