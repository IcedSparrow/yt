# Decyzje podjęte bez pytania i rundy kontroli – „Jak działa silnik diesla”

## A. Decyzje podjęte bez pytania

| # | Decyzja | Dlaczego |
|---|---|---|
| 1 | Styl: precyzyjny rysunek techniczny (cienkie linie, kreskowanie przekrojów, osie kreska-kropka, linia przerwania korpusu) zamiast fotorealistycznego 3D jak w referencji | Brief: „blueprint / przekrój inżynierski”. Obraz udający zdjęcie wymaga Twojej zgody. |
| 2 | Mechanika liczona, nie animowana ręcznie: układ korbowy (r = 190, korbowód 420), krzywki obracają się z połową prędkości wału, a zawory otwierają się z profilu krzywki | Jeden spójny model, wiarygodny ruch, brak „pływania” części |
| 3 | Stopień sprężania wynika z geometrii: tłok w DMP / GMP daje dokładnie 20:1, a licznik „do 20×” liczy się na żywo z położenia tłoka | Liczba na ekranie zgadza się z ruchem |
| 4 | Wtrysk pokazany w GMP, a samozapłon tuż przed ruchem w dół (36,16 s), nie wcześniej | Fakt techniczny (patrz M3 w analizie) i zgodność ze słowami |
| 5 | Kolor gazu ma znaczenie: niebieski = powietrze, pomarańczowy = ciepło i spalanie, szary = spaliny, żółty = paliwo | Brief: kolor niesie znaczenie |
| 6 | Kolor ramki aktywnego słowa w napisach zmienia się z fazą (niebieski w ssaniu i sprężaniu, pomarańczowy przy temperaturze i pracy, szary w wydechu, turkus w części o aplikacji) | Ten sam kod kolorów co na modelu |
| 7 | Powiększenie napisu tylko na: „iskry” (hook), „dwudziestokrotnie”, „pięćset stopni”, „samoczynnie”, „Bez iskry” (podsumowanie) | Brief: zoom tylko na 3–4 słowach. „Bez iskry” liczę jako to samo słowo-klucz w dwóch miejscach. |
| 8 | Delikatny push kamery (+7%) tylko na samozapłonie | Najważniejszy moment filmu, jedyny ruch kamery „na akcent” |
| 9 | Kolejność przy temperaturze: najpierw kolor cząstek (26,42–27,0), potem licznik 20 → 500°C+ (27,0–27,5) | Zasada: etykieta czeka, aż skończy się zmiana koloru |
| 10 | Pigułka „KROK n/4” u góry ekranu | Orientacja widza; pomysł podobny do referencji, ale własne wykonanie |
| 11 | Pętla cyklu zamienia się w licznik „~400 CYKLI / MIN” z przypisem „bieg jałowy ~800 obr/min · 1 cykl = 2 obroty wału” | Zaakceptowane („6. tak”). Dodałem bieg jałowy, żeby liczba miała odniesienie. |
| 12 | Świeca żarowa: osobna karta pełnoekranowa (szron → rozżarzenie) | Temat „zimny start” jest czytelniejszy w zbliżeniu niż w małym modelu |
| 13 | Makiety aplikacji w brandingu IleZaKm z przykładowymi danymi, z dopiskiem „Makieta poglądowa · dane przykładowe” | Twoja zgoda (pkt 4) i uczciwość wobec widza |
| 14 | Na karcie profilu nie ma liczby obserwujących, ocen ani odznak sklepów | Nie wymyślam danych o profilu |
| 15 | Muzyka: własny, cichy podkład syntezowany, dostarczony jako osobna wersja | „Jak będzie lepiej”. Nie mogę odsłuchać, więc zostawiam wybór Tobie. |
| 16 | Hook B (zawiera „ZERO ISKRY”) ma sam lektor, bez trzasków iskry | Dźwięk iskry przeczyłby obrazowi |
| 17 | Pod wspólne funkcje wydzieliłem `lib.js` (z projektu Launch Control) | Spójny styl obu filmów, szybsze kolejne odcinki |
| 18 | Branding: stary, spójny z Launch Control (ciemne studio, pomarańcz `#EDA63F`, w części o aplikacji turkus `#2CC6EE` na petrolowym tle) | Twoja decyzja: „zostaw stary spójny”. Nowa paleta z briefu NIE została użyta. |

## B. Runda kontroli 1 (kadry kluczowe + pełny render, 1 kl./s)

| Problem | Poprawka |
|---|---|
| Licznik sprężania pokazywał 10,5× zamiast 20× | Poprawiony wzór (objętość mierzona od płaszczyzny głowicy) |
| „do 20×” nachodziło na pasek objętości, „500°C+” na łuk termometru | Paski przeniesione pod liczby, łuk usunięty |
| Przeciwwaga wału po złej stronie (obrót o 90°) | Przeciwwaga zawsze naprzeciw czopa |
| Etykiety po prawej podchodziły pod krawędź ekranu | `callout` pilnuje marginesu 80 px |
| „SILNIK DIESLA” i „TAK DZIAŁA DIESEL” nachodziły na model | Kamery INTRO / FULL / COMPACT przesunięte niżej, tytuł mniejszy |
| Hook B: brak napisów, potem „PONAD 500°C” na modelu | Dodane wywołanie sceny, model mniejszy i wyżej |
| „SAMO POWIETRZE” zostawało w kadrze przy zoomie i wypadało za krawędź | Etykieta znika przed zoomem |
| Pusta klatka ~4,2–4,6 s (hook już zniknął, model jeszcze nie) | Model zaczyna się kreślić od 3,8 s |
| Ekran „Wydatki” był widoczny ~1 s, a jego animacje kończyły się po zmianie ekranu | Animacje przyspieszone do 76,4–77,0 s |
| Końcówka 82–87,5 s była statyczna | Tagi CIEKAWOSTKI / PORADY / DLA KIEROWCÓW pojawiają się przed słowami, logo ma odblask |
| SFX za ciche (30–50 dB pod głosem) | SFX +8 dB, uderzenia −6 dB względem reszty, muzyka +4 dB |

## C. Runda kontroli 2 (finalny plik MP4, co 0,5 s + dźwięk + parametry)

| Sprawdzenie / problem | Wynik / poprawka |
|---|---|
| Ekran „Przypomnienia” był pusty przez ~1 s (77,5–78,6) | Karty pojawiają się od 78,15 s (zawsze przed wypowiedzeniem słowa) |
| „TAK DZIAŁA DIESEL” wjeżdżało, gdy kamera jeszcze się ruszała (dwa ruchy naraz) | Tytuł startuje po zakończeniu ruchu kamery (59,66 s) |
| Synchronizacja lektora: początek (iskry 1,58), środek (samoczynnie 36,16 – rozbłysk, uderzenie), koniec (kierowców 87,16) | OK – napisy, animacje i SFX trafiają w słowa |
| Napisy: jedno miejsce, jeden styl, nad dolnymi 20%, nigdy na modelu ani etykietach | OK we wszystkich 176 sprawdzonych klatkach |
| Każde duże słowo i etykieta widoczne przed wypowiedzeniem | OK (karty podsumowania, tagi końcowe, liczniki, przypomnienia) |
| Cięcie po ostatnim słowie | 0,39 s (koniec lektora 87,16 → koniec filmu 87,55) |
| Głośność | −14,3 / −14,4 LUFS, szczyt −1,8 dBTP (FINAL, z muzyką, bez SFX) |
| Parametry pliku | H.264 High, 1080×1920, 30 kl./s, BT.709, AAC 320 kb/s 48 kHz, faststart |
| Okładki A / B / C | OK – nic nie dotyka krawędzi, logo na dole |
