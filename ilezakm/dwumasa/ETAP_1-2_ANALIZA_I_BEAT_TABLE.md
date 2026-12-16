# „Stuka Ci dwumasa?” – Etap 1–2 (analiza + tabela beatów)

## 1. Materiały

| Plik | Co to jest | Parametry |
|---|---|---|
| `ElevenLabs_…Adam….mp3` | Lektor | 144,85 s, −24,0 LUFS, szczyt −0,7 dBFS. Ostatnie słowo kończy się w 144,62 s. |
| `Zanim_zapłacisz_4_5_tys…mp4` | Cudzy film na ten sam temat, traktuję go jako **referencję struktury** | 576×1024, 134,3 s, 30 kl./s |
| Nagranie z twarzą | **Brak** | Zgodnie z briefem film powstaje bez twarzy: grafiki, przebitki i motion graphics pod głos. |
| Zdjęcia | **Brak** | Patrz pytanie 1. |
| Referencja efektów | **Brak osobnego pliku** | Ruch biorę z referencji struktury, z wyłączeniem jej przejść typu glitch. |

### Lektor
Transkrypcja (faster-whisper) zgadza się ze skryptem słowo w słowo. Różnice w pisowni („wydaś”, „o sprzętu”) to błędy rozpoznawania mowy, nie lektora. Napisy będą brane ze skryptu.
Przerwy między zdaniami trwają 0,2–0,7 s, nie ma pomyłek ani dublowanych ujęć. Zgodnie z briefem („ulepszony plik głosu – bez zmian”) nie tnę lektora. Ustawię go tylko na −14 LUFS z fade'ami 10 ms.
**Film potrwa ok. 2:25** (144,62 s + 0,4 s). To długo jak na Reels, ale nie skracam Twojego tekstu bez zgody.

### Co biorę z referencji struktury
- **Układ:** ciemne, granatowo-grafitowe studio z jednym obiektem na środku (silnik + skrzynia, przekrój dwumasy) i dużo powietrza wokół.
- **Nagłówek u góry:** mały kicker w mono („KOSZT”, „OBIETNICA”) z cienką linią, pod nim 1–2 linie dużego, wąskiego tekstu. Jedno słowo kluczowe jest w kolorze.
- **Otwarta pętla:** ramka „NA KOŃCU: ???” wisi przez pierwszą połowę filmu. U nas będzie to **„NAJWIĘKSZY WRÓG: ???”**, odsłaniane w 63,7 s.
- **Grafiki z cienkiej linii:** półokrągłe zegary z podziałką, wykresy liniowe (drgania silnika → sprężyny → skrzynia), pedał sprzęgła z falą „STUK / CISZA”.
- **Karta kosztu:** jasna karta jak rachunek z warsztatu, a kwota w mono w kolorze ostrzeżenia.
- **Tempo:** nowa informacja wizualna co ok. 2–3 s, zawsze w tym samym miejscu ekranu.
- **Czego NIE biorę:**
  - przejść typu datamosh i pikselizacji (Twoje zasady: tylko spokojne przejścia);
  - cudzych ujęć z logo Hondy, VW i innych marek;
  - ich kwot 1 800 zł ani tekstów.

### Branding (z tego briefu, nowy względem poprzednich filmów)
- **Tło i powierzchnie:** tło #0E0F12, karty #1A1D23 z ramką 1 px #2A2E36 i promieniem 24 px.
- **Akcenty:** główny #FF6A1A, drugi #2ED3A0, ostrzeżenie #FF3B3B.
- **Tekst:** #F5F5F7, wyciszony #8A8F98.
- **Fonty:** Montserrat ExtraBold, Inter SemiBold, JetBrains Mono. Wszystkie mają polskie znaki, licencja OFL.
- **Uchwyt:** @IleZaKm.

## 2. Kontrola merytoryczna (przed animacją)

| Zdanie | Ocena |
|---|---|
| Dwie masy + sprężyny tłumiące drgania | ✅ Zgodne z budową. Na rysunku dam sprężyny łukowe między masą pierwotną a wtórną. |
| Objawy: luz, metaliczny stukot, wibracje, szarpanie przy uruchamianiu i gaszeniu | ✅ |
| Poduszka silnika, wtryskiwacze, napinacz paska osprzętu jako inne przyczyny | ✅ Rysuję **pasek osprzętu** (wielorowkowy), nie rozrząd. |
| Zmiana dźwięku po wciśnięciu sprzęgła = wskazówka, nie dowód | ✅ Etykieta „wskazówka ≠ dowód”. |
| 5. bieg, 1200 obr./min, gaz do podłogi pod górę | ✅ Klasyczne „duszenie” silnika. |
| Sztywne koło zamiast dwumasy: drgania, komfort, obciążenie skrzyni | ✅ |
| **„cztery i pół tysiąca złotych”** | ⚠️ Kwota zależy mocno od auta: od ok. 2 tys. do ponad 8 tys. zł z robocizną. W skrypcie to Twój przykład, więc go zostawiam. Pod licznikiem proponuję mały dopisek w mono **„PRZYKŁADOWY KOSZT Z WYMIANĄ”** (pytanie 3). |

## 3. Plan wykonania i tabela beatów

**Układy (rotacja, bez twarzy):**
- **[P]** Pełny ekran: obiekt lub schemat na środku, nagłówek u góry (główny układ referencji).
- **[K]** Pływająca karta w górnej połowie, pod nią przebitka.
- **[S]** Split: grafika u góry, przebitka na dole, ostra linia podziału.
- **[W]** Duże słowo na ciemnym tle.

**Strefy kadru:**
- Nagłówek: y 150–420.
- Asset: y 450–1250.
- Napisy (Inter SemiBold 64 px): stała linia y ≈ 1400, powyżej dolnych 20%. Lewy margines 80 px, prawy 150 px (przyciski aplikacji).

| # | Czas (s) | Słowa | Układ | Nagłówek (kicker / duże słowo) | Animacja (jedna rzecz naraz) | Co robi referencja |
|---|---|---|---|---|---|---|
| 1 | 0,00–1,08 | Stuka Ci dwumasa? | P | DIAGNOZA / STUKA CI **DWUMASA?** | **Hook A:** dwumasa na grafitowym tle, delikatny dolly-in | Duży napis + obiekt na środku |
| 2 | 1,56–4,90 | Zanim wydasz 4,5 tys. zł… posłuchaj! | P→K | KOSZT / **4 500 ZŁ** | Licznik w mono odlicza do „4 500 zł” (#FF3B3B), karta rachunku wjeżdża i staje; „?” + „Na pewno dwumasa?” | Karta wyceny warsztatu |
| 3 | 5,60–8,64 | Nie każdy stukot oznacza uszkodzone koło | W | **USZKODZONA** | Cienka linia przekreśla słowo na „nie każdy” | „STUKOT ≠ DWUMAS” |
| 4 | 8,94–13,22 | a jeden popularny nawyk… żywotność | P | NAWYK / **JEDEN NAWYK** | Pojawia się ramka „NAJWIĘKSZY WRÓG: ???” (otwarta pętla) | Ramka „NA KOŃCU: ???” |
| 5 | 13,82–16,08 | Zacznijmy od tego, jak działa dwumasa | S | BUDOWA / **JAK DZIAŁA?** | Przebitka: przekrój silnik + skrzynia, ruch kamery | Obiekt 3D obraca się |
| 6 | 16,56–19,32 | Klasyczne koło… jedna sztywna masa | P | KLASYCZNE / **JEDNA MASA** | Line art rysuje się sam: jedno koło z wieńcem zębatym | Szare koło, podpis mono |
| 7 | 19,84–25,36 | Dwumasa… dwóch mas… sprężyn… tłumią drgania | P | DWUMASA / **DWIE MASY + SPRĘŻYNY** | Przekrój: masa 1, potem masa 2, potem sprężyny łukowe; sprężyny lekko się uginają | Przekrój ze sprężynami |
| 8 | 25,76–29,50 | Wyobraź sobie amortyzator… | P | ANALOGIA / **AMORTYZATOR** | Schemat SILNIK → DWUMASA → SKRZYNIA rysuje się od lewej | Schemat 3 linii |
| 9 | 29,50–36,62 | płynniej… chroniona… mniej szarpnięć | P | EFEKT / **GŁADKO** (#2ED3A0) | Poszarpana linia drgań wchodzi i wychodzi wygładzona | Czerwona fala → zielona linia |
| 10 | 36,88–40,00 | Z czasem sprężyny… się zużywają | K | ZUŻYCIE / **Z CZASEM** | Przebitka warsztatu; sprężyny na karcie bledną z pomarańczowych na szare | Sprężyny „pękają” |
| 11 | 40,20–46,66 | luz, stukot, wibracje, szarpanie… | P | OBJAWY / **4 SYGNAŁY** | 4 karty objawów rozdają się na kolejnych słowach; na „stukot” delikatny metaliczny stuk (wersja SFX) | Kolejne hasła |
| 12 | 47,00–47,82 | Ale uwaga! | W | **ALE UWAGA!** | Słowo wjeżdża (#FF6A1A) | — |
| 13 | 48,04–55,32 | poduszka, wtryskiwacze, napinacz paska | P | INNE PRZYCZYNY / **TO NIE ZAWSZE DWUMASA** | Lista kontrolna: 3 pozycje z cienkimi ikonami odhaczane na słowach | „Zużyta poduszka”, „na jednym cylindrze” |
| 14 | 55,64–62,86 | po wciśnięciu sprzęgła… wskazówka… nie dowód | P | TEST / **WCIŚNIJ SPRZĘGŁO** | Pedał wciska się, fala zmienia kształt; pigułka „WSKAZÓWKA ≠ DOWÓD” | Pedał + fala STUK/CISZA |
| 15 | 63,20–66,02 | największy wróg tego podzespołu | W | **NAJWIĘKSZY WRÓG** (#FF3B3B) | Ekran ściemnia się, ramka „???” rozwiązuje się; punch-in na słowie | — |
| 16 | 66,14–72,66 | piąty bieg, 1200 obr., wzniesienie, gaz do podłogi | P | NAWYK / **5. BIEG · 1200** | Kolejno: kontrolka „5”, zegar na 1200, linia drogi pod górę, pasek gazu do 100% | Zegar „DUSZENIE” |
| 17 | 73,04–77,94 | drgać… pulsacje momentu | P | DUSZENIE / **PULSACJE** | Wykres sinusoidy, amplituda rośnie | Piki „granica projektu” |
| 18 | 78,24–83,56 | Powtarzasz to codziennie?… ekonomicznie | K | CODZIENNIE / **SZYBSZE ZUŻYCIE** | Kalendarz/licznik dni, pasek zużycia rośnie; przebitka jazdy | „Kilkanaście tysięcy km” |
| 19 | 83,86–86,32 | Zamiast dusić silnik, zredukuj bieg | P | ROZWIĄZANIE / **ZREDUKUJ BIEG** (#2ED3A0) | Kontrolka 5 → 4 → 3, wskazówka płynnie w zieloną strefę; punch-in | Zielony łuk „OBROTY” |
| 20 | 86,32–91,08 | Niskie obroty nie są problemem… dużej mocy | S | ZASADA / **NISKIE OBROTY ≠ PROBLEM** | Dwa stany: „spokojna jazda ✓ / pełny gaz ✗” | — |
| 21 | 91,28–103,90 | sztywne koło?… Taniej ≠ lepiej… 3 minusy | P | JEDNOMASA? / **TANIEJ ≠ LEPIEJ** | Dwie karty obok siebie; tańsza dostaje 3 minusy na słowach | Paski „wibracje / zużycie skrzyni” |
| 22 | 104,60–110,72 | Zapamiętaj!… technika jazdy… żywotność | W→K | **ZAPAMIĘTAJ** | Jedna karta podsumowania w 1 zdaniu; punch-in na słowie | „Dwumas nie jest awaryjny” |
| 23 | 111,04–115,50 | wymieniałeś już?… napisz w komentarzu | K | TWOJA KOLEJ / **ILE ZAPŁACIŁEŚ?** | Okno komentarza samo wpisuje „Wymieniałem za … zł” (bez liczników, bez profili) | — |
| 24 | 115,50–136,66 | aplikacja + 5 funkcji + bez konta | P | APLIKACJA / **ILEZAKM** | Makieta telefonu (pytanie 2); 5 kart funkcji na słowach; pigułka „Bez zakładania konta” | — |
| 25 | 136,92–145,02 | Zaobserwuj… sporo pieniędzy | W | **Zaobserwuj @IleZaKm** | Podkreślenie #FF6A1A rysuje się; koniec 0,4 s po ostatnim słowie | — |

**Hooki do podmiany (4 s):**
- **A „Cena”** – w filmie głównym.
- **B „Stukot”** – fala dźwięku rysuje się wokół dwumasy, „STUK?”, a fala zatrzymuje się na „posłuchaj”.
- **C „Nawyk”** – zegar 1200 obr./min, kontrolka „5”, napis „Ten nawyk niszczy dwumasę”.

**Dźwięk:**
- **Wersja 1:** lektor −14 LUFS i cichy podkład minimal tech/ambient.
- **Wersja 2:** to samo plus subtelne SFX (tick, swoosh, klik, stuk na „stukot”, niski hit na CTA).
