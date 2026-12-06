# IleZaKm — „Czy Launch Control niszczy skrzynię biegów?”
## Etap 1 (analiza) + Etap 2 (beat table) — do akceptacji

Status: **czeka na Twoją akceptację**. Nic nie zostało jeszcze zmontowane ani wyrenderowane.

---

## 1. Co faktycznie dostałem

| Plik | Co to jest | Parametry |
|---|---|---|
| `02cb223e….mov` | **Nie jest to surowe nagranie z kamery.** To gotowy, wcześniejszy film IleZaKm („diesel vs benzyna / obroty”) — w 100% motion design, bez twarzy. Traktuję go jako **STRUCTURE + EFFECTS REFERENCE**. | 1080×1920, 30 fps, 94,7 s, H.264 ~575 kb/s (mocno skompresowany), audio −14,9 LUFS |
| `ElevenLabs_…Adam…pvc….mp3` | Lektor do tego scenariusza (głos ElevenLabs, profil „Adam”). Traktuję jako **jedyną ścieżkę narracji** — nie generuję żadnych nowych wypowiedzi. | 88,6 s, mono, 44,1 kHz, **−23,0 LUFS**, TP −0,7 dBTP; mowa kończy się na 88,44 s |
| `IMG_4956.jpeg` | Twoja propozycja hooka tekstowego (karta: LAUNCH CONTROL / NISZCZY TWOJĄ SKRZYNIĘ? / Twój samochód może pamiętać każdy start!) | — |
| `IMG_4515.png` | Ikona aplikacji: zielono-turkusowe tło, granatowe auto z „uśmiechem”, żółta droga, kropla | 480×480 |

**Brakuje:** nagrania z kamery (twarzy), zrzutów / nagrań ekranu aplikacji, licencjonowanych przebitek motoryzacyjnych, muzyki z prawami, pełnego brand booka (fonty, logo wektorowe).

### Konsekwencje
1. **Layouty A, B, C (z Twoją twarzą) są niewykonalne** — nie ma materiału z kamery. Film będzie (jak referencja) w formacie *faceless*: motion design + lektor. Jeśli chcesz wersję z twarzą — potrzebuję nagrania.
2. **Prezentacja aplikacji (Layout G) wymaga prawdziwych ekranów.** Nie wygeneruję fałszywego UI. Bez screenów mogę pokazać tylko ikonę + typografię + CTA.
3. **Brak przebitek wideo** — nie mam licencjonowanego materiału z Golfa GTI/R, a generowanie AI wideo konkretnego modelu VW grozi błędami technicznymi i wyglądem „AI”. Proponuję zamiast tego **wektorowe animacje techniczne w stylu referencji** (patrz kierunek kreatywny).

---

## 2. Analiza referencji (wzorzec, który przenoszę na nowy film)

- **Tło:** prawie czarne (#07–#10 szarości) z **miękkim, ciepłym snopem światła z góry** i lekką winietą. Zero ziarna, zero glow na tekście.
- **Linia postępu** u góry (cienka, pomarańczowa, ~y 70/960) — działa jak pasek retencji.
- **Typografia:** wąski, bardzo gruby grotesk (charakter „condensed”) w nagłówkach, napisy dolne w tym samym kroju, **karaoke-highlight**: aktywne słowo w pomarańczowej obwódce, przyszłe słowa przygaszone szare.
- **Kolory (zmierzone z klatek):** pomarańczowy akcent `#EDA63F`, niebieski porównawczy `#64A9DE`, czerwony ostrzegawczy (strefa czerwona obrotomierza), turkus/petrol w części aplikacji `#002033 → #013149`.
- **Grafika:** cienkie linie, płaskie ikony line-art (auto Le Mans, rakieta/młotek), zegary z ruchomą wskazówką i licznikiem cyfr, etykiety-„chipy” w obramowanych prostokątach, wykres z rysowaną linią.
- **Montaż:** brak twardych cięć (detekcja scen nie znalazła ani jednego cięcia >0,3) — wszystko to płynne odsłanianie/zanikanie elementów na stałym tle. Zmiana treści co ~3–4 s.
- **Część aplikacji:** karta z ikoną + „Pobierz na Google Play”, makieta ekranu „Koszty utrzymania”, powiadomienie „Przegląd techniczny”, karta profilu „Obserwuj”.

### Co poprawiam względem referencji (żeby wyglądało „na 2000 USD”)
- Strona techniczna: zamiast pojedynczych ikon — **jeden spójny, rysowany cienką linią schemat układu napędowego** (silnik → skrzynia DSG z dwoma sprzęgłami → półosie → koła), który „żyje” przez całą część środkową i jest podświetlany odcinkami. To daje ciągłość zamiast zbioru slajdów.
- Ruch: easing cubic/expo-out, bez sprężynowania; jeden ruch dominujący na raz.
- Render wektorowy z kodu → **ostry master 2160×3840** + 1080×1920 (referencja ma widoczne artefakty kompresji 575 kb/s — eksport 15–25 Mb/s).

---

## 3. Uwagi merytoryczne (przed montażem — proszę o decyzję)

| # | Fragment | Uwaga | Propozycja |
|---|---|---|---|
| M1 | „Sprzęgła się nagrzewają” | Liczba mnoga jest poprawna dla **skrzyni dwusprzęgłowej (DSG)**. W manualu jest jedno sprzęgło, w klasycznym automacie z przekładnią hydrokinetyczną mechanizm jest inny. Golf GTI z **manualem nie ma Launch Control**. | Wizualizacja pokazuje **DSG (dwa sprzęgła)**. Opcjonalnie mały przypis na ekranie: „dot. m.in. wersji z DSG”. Nie zmieniam lektora. |
| M2 | „Sterownik zapisuje liczbę wykonanych procedur startowych” | Zgodne z szeroko opisywaną funkcją sterowników DSG w autach grupy VW (licznik startów z Launch Control odczytywany w diagnostyce). Licznik może zostać **wyzerowany po wymianie / aktualizacji sterownika** — niski licznik nie jest więc dowodem. | Panel diagnostyczny z etykietą **„PRZYKŁADOWA WIZUALIZACJA”**, bez konkretnej wartości udającej odczyt. Opcjonalnie przypis o możliwym wyzerowaniu (to tekst, którego nie mówisz — tylko za Twoją zgodą). |
| M3 | „rachunkiem na kilka tysięcy złotych” / „tysiące złotych” | Brak podanych kwot — nie wymyślam konkretnych cen. | Animacja „rachunku”, na którym cyfry kwoty są zamaskowane (`_ _ _ _ zł`) + tekst „KILKA TYSIĘCY ZŁ”. |
| M4 | „pobierz moją **darmową** aplikację” | Potrzebuję potwierdzenia: czy jest darmowa, na jakich platformach (referencja pokazuje Google Play — czy jest też App Store?), czy **wszystkie wymienione funkcje** istnieją (budżet miesięczny, przypomnienia o przeglądzie / OC / oleju). | Bez potwierdzenia nie wstawiam badge’y sklepów. |
| M5 | Wymowa TTS: „R-kę”, „OC”, „GTI” | Nie mogę odsłuchać pliku; rozpoznawanie mowy (ASR) jest zablokowane przez sieć tego środowiska. | Odsłuchaj proszę 45,7–48,0 s i 73,3–82,1 s. |

---

## 4. Kierunek kreatywny

**„Pod maską — premium technical explainer”.** Ciemne, kinowe tło IleZaKm ze snopem światła (ciągłość z poprzednim filmem = rozpoznawalność serii), na którym rysuje się cienką linią układ napędowy. Ciepłe światło/pomarańcz = adrenalina i moment obrotowy; chłodny błękit = „normalne ruszanie”; czerwień tylko przy kosztach/przeciążeniu (oszczędnie). Część o aplikacji przechodzi płynnie w tonację petrol/turkus (jak w referencji) — wyraźnie inny akt, ale ten sam system.

**Łuk narracyjny:** Pytanie (hook) → mechanizm (co się dzieje) → cena (mechanika płaci) → zwrot akcji (auto pamięta) → praktyczna rada (GTI/R) → werdykt → morał (sekundy vs tysiące) → naturalny most: „ile naprawdę kosztuje Cię auto” → aplikacja → follow.

### System wizualny (propozycja — do potwierdzenia, bo masz 2 różne logotypy)
| Rola | Kolor |
|---|---|
| Tło | `#08090B` + snop `#2A2420` 20% |
| Akcent główny (słowa kluczowe, moment) | `#EDA63F` |
| Akcent chłodny („normalnie”, porównania) | `#64A9DE` |
| Ostrzeżenie (koszty, przegrzanie) | `#E5484D` — max kilka razy w filmie |
| Panele / karty | `#14161A`, obramowanie 1 px `#FFFFFF14`, promień 28 px |
| Akt aplikacji | gradient `#001320 → #013149`; akcent z ikony `#24B09B` / `#FEDA4A` |
| Tekst | `#FFFFFF`, przygaszony `#8A8F98` |

**Typografia:** nagłówki — wąski gruby grotesk (w środowisku nie mam kroju z referencji; mam **Inter / Inter Display**). Jeśli podeślesz plik fontu używanego w poprzednim filmie (wygląda na rodzinę typu „condensed bold”), użyję go — będzie 1:1 spójne z serią. Inaczej: Inter Display Black/ExtraBold.

**⚠ Logo:** w referencji ikona aplikacji jest granatowo-cyjanowa z realistycznym autem i napisem „IleZaKm”; przesłana ikona jest zielona z kreskówkowym autem. **Która jest aktualna?**

### Trzy alternatywne hooki (0–4 s, ten sam lektor: „Launch Control niszczy skrzynię biegów? Kilka sekund…”)
| Hook | Główny element | Nagłówek | Jedna animacja |
|---|---|---|---|
| **H1 – ryzyko finansowe** | Rachunek z warsztatu z zamaskowaną kwotą | KILKA SEKUND = TYSIĄCE ZŁOTYCH? | Rachunek „drukuje się” w górę, w momencie „rachunkiem” kwota podświetla się na czerwono |
| **H2 – ciekawostka techniczna** | Minimalistyczny panel diagnostyczny „LICZNIK STARTÓW” (przykładowa wizualizacja) | TWÓJ SAMOCHÓD PAMIĘTA KAŻDY START? | Cyfry licznika przeskakują jak w liczniku mechanicznym |
| **H3 – dynamiczny (główny)** | Obrotomierz: wskazówka zatrzymuje się na podwyższonych obrotach, „launch” → impuls momentu przelatuje do kół | LAUNCH CONTROL NISZCZY SKRZYNIĘ? | Wskazówka + fala światła wzdłuż układu napędowego |

H3 jest najbliższy Twojej karcie z IMG_4956 i pierwszym słowom lektora — proponuję go jako wersję główną. Twoja karta ma 3 poziomy tekstu naraz; zgodnie z zasadą „jeden nagłówek” rozbijam je w czasie: „LAUNCH CONTROL / NISZCZY SKRZYNIĘ?” na 0–2,1 s, a „Twój samochód może pamiętać każdy start!” pojawia się dokładnie, gdy lektor to mówi (7,1 s).

---

## 5. BEAT TABLE

Źródło czasu: **ścieżka lektora (MP3)** — nie ma nagrania z kamery. Granice zdań wyznaczone z detekcji pauz (zgodne ze scenariuszem; dokładność ±0,05 s). Czas finalny = czas MP3 (lektor bez cięć: pauzy 0,2–0,5 s są naturalne i krótkie — nie skracam ich, bo to TTS bez pomyłek). Koniec filmu: **88,85 s** (0,4 s po ostatnim słowie).
Layouty: **D** cinematic, **E** technical explainer, **F** financial impact, **G** app showcase, **K** kinetic headline (wariant z referencji). „Ref” = odpowiadający moment w filmie referencyjnym.

| # | Czas | Lektor | Layout | Obraz / animacja | Napisy (słowa kluczowe) | SFX | Cel | Ref |
|---|---|---|---|---|---|---|---|---|
| 1 | 0,00–2,09 | Launch Control niszczy skrzynię biegów? | K+E | **HOOK H3.** Klatka 0 już pełna: obrotomierz w snopie światła, wskazówka trzyma podwyższone obroty (bez liczby udającej konkretne auto). Nagłówek LAUNCH CONTROL (biały) / NISZCZY SKRZYNIĘ? (pomarańcz→czerwień na „niszczy”) | nagłówek = napis; brak dolnych napisów | niski „rumble” biegu jałowego narastający | stop-scroll bez dźwięku | 0:00 dwa zegary + nagłówek |
| 2 | 2,49–6,94 | Kilka sekund świetnej zabawy może skończyć się rachunkiem na kilka tysięcy złotych. | F | Wskazówka „puszcza” → zegar odjeżdża w górę i maleje; z dołu wjeżdża karta-rachunek, kwota zamaskowana; na „kilka tysięcy złotych” chip **KILKA TYSIĘCY ZŁ** (czerwony obrys) | **kilka sekund** / **rachunkiem** / **tysięcy złotych** | krótki „launch” + cichy druk paragonu | kontrast zabawa vs koszt | 0:16 duża liczba |
| 3 | 7,13–11,08 | A co ciekawsze, Twój samochód może pamiętać każdy taki start! | K | Rachunek gaśnie; w centrum ikonka sterownika (chip z pinami) z pulsującą kropką „REC”; nagłówek **TWÓJ SAMOCHÓD PAMIĘTA KAŻDY START** | **pamiętać** (pomarańcz) | jeden „tick” elektroniczny | otwarta pętla — obietnica na 37 s | 0:08 „3 powody” |
| 4 | 11,53–13,31 | Zobacz, co dzieje się pod maską. | E | Transition: snop światła zjeżdża w dół, rysuje się cienką linią **schemat napędu** (silnik → DSG → półosie → koła, widok z góry) | **pod maską** | subtelny whoosh | wejście w akt techniczny | 0:20 tłok w snopie |
| 5 | 13,70–17,04 | Podczas normalnego ruszania napęd jest obciążany stopniowo. | E | Schemat w **błękicie**; mała krzywa obciążenia rysuje się łagodnie od lewej (bez osi z wartościami); fala światła płynie powoli wzdłuż napędu | **normalnego** (błękit) / **stopniowo** | brak | punkt odniesienia | 0:56 wykres momentu |
| 6 | 17,44–21,3* | Launch Control utrzymuje podwyższone obroty silnika, | E | Ten sam wykres: obok pojawia się mini-obrotomierz; wskazówka wskakuje i **stoi** na podwyższonych obrotach (strefa podświetlona, bez konkretnej wartości) | **podwyższone obroty** | narastające obroty (hold) | pokazanie mechanizmu | 0:24 zegar 8000 |
| 7 | 21,3*–25,07 | a podczas startu błyskawicznie przekazuje ogromny moment obrotowy na koła. | E (kluczowy moment ★) | Druga krzywa (pomarańcz) strzela pionowo obok błękitnej; **fala pomarańczowego światła przelatuje** silnik→sprzęgła→półosie→koła w ~0,4 s; jedyny mocniejszy ruch kamery (krótki push-in) | **ogromny moment obrotowy** (duży typograficzny element) | jeden głęboki „hit” na „ogromny” | ★ punkt kluczowy | 0:56 wykres |
| 8 | 25,52–31,26 | Sprzęgła się nagrzewają, półosie pracują pod ogromnym obciążeniem, a opony szybciej się zużywają. | E | Trzy podświetlenia **po kolei**, zsynchronizowane ze słowami: (a) zoom na DSG — dwa pakiety sprzęgieł, kolor przechodzi chłodny→ciepły (bez ognia), chip „SPRZĘGŁA”; (b) półoś podświetlona, strzałki sił skręcających, chip „PÓŁOSIE”; (c) przekrój opony, delikatne „ścieranie” bieżnika, chip „OPONY” | **sprzęgła** / **półosie** / **opony** | 3 subtelne mechaniczne kliknięcia | wizualne wyjaśnienie | 0:36 dwa tłoki + chipy |
| 9 | 31,76–35,99 | Ty zyskujesz ułamki sekundy, ale mechanika musi za to zapłacić. | F (★) | Split w kadrze: z lewej stoper „−0,x s” (bez wartości — zamaskowane jak w rachunku), z prawej trzy podświetlone części; na „zapłacić” części łączą się linią w znak „zł” / kartę kosztu w czerwieni | **ułamki sekundy** / **mechanika musi zapłacić** | szybki tick stopera → niski akcent | ★ punkt kluczowy, kontrast | 0:52 wynik 3:0 |
| 10 | 36,41–37,58 | I teraz najciekawsze! | K | Wszystko gaśnie do czerni, zostaje snop — pauza wizualna 0,3 s, nagłówek **NAJCIEKAWSZE** | **najciekawsze** | cisza → mały „riser” | reset uwagi (połowa filmu) | 1:08 „A Ty?” |
| 11 | 37,84–42,11 | W niektórych samochodach sterownik zapisuje liczbę wykonanych procedur startowych. | E (★) | Powrót obiecanego w #3 chipu sterownika → rozwija się w **panel diagnostyczny** (karta, monospace JetBrains Mono): „LICZNIK PROCEDUR STARTOWYCH”, cyfry przewijają się i zatrzymują na `– – –`; etykieta **PRZYKŁADOWA WIZUALIZACJA** | **sterownik zapisuje** / **liczbę startów** | delikatne cyfrowe tiki | ★ zwrot akcji, domknięcie pętli | 0:44 tłok + wymiar |
| 12 | 42,51–45,26 | Serwis może odczytać te dane podczas diagnostyki. | E | Z panelu wychodzi linia do ikony złącza OBD/laptopa (line-art); pasek „ODCZYT…” wypełnia się | **diagnostyki** | jeden UI-click | wiarygodność | — |
| 13 | 45,72–48,04 | Kupujesz używanego Golfa GTI albo R-kę? | D/E | Line-art **kompaktowego hatchbacka** (sylwetka generyczna, bez logo VW — brak licencji na znak i realne nagrania); chipy **GOLF GTI** / **GOLF R** wskakują na nazwach | **Golfa GTI** / **R-kę** | brak | praktyczne zastosowanie | 1:00 auto Le Mans line-art |
| 14 | 48,36–49,90 | Warto sprawdzić ten licznik! | K | Hatchback przesuwa się w lewo, z prawej wraca mini-panel licznika z ✓ „SPRAWDŹ PRZED ZAKUPEM” | **sprawdzić ten licznik** | potwierdzający „ding” (cichy) | rada do zapisania (save) | 1:04 chip „ZWYCIĘZCA” |
| 15 | 50,33–52,18 | Czy Launch Control jest więc szkodliwy? | K | Pytanie jako nagłówek, wagę symbolizuje minimalistyczna waga/suwak „OK ⟷ ZUŻYCIE” | **szkodliwy?** | brak | werdykt — napięcie | 0:40 „Który szybciej?” |
| 16 | 52,58–56,28 | Sporadyczne używanie zgodnie z instrukcją nie musi oznaczać awarii. | E | Suwak przesuwa się do zielonego/błękitnego „OK”; ikonka instrukcji (książka) | **sporadyczne** / **zgodnie z instrukcją** | brak | rzetelność (nie straszymy) | — |
| 17 | 56,60–60,61 | Jednak częste, agresywne starty przyspieszają zużycie podzespołów. | E/F | Suwak jedzie do czerwieni; licznik startów rośnie, a trzy części z #8 ponownie się podświetlają, pasek „zużycie” przyspiesza | **częste, agresywne** / **zużycie** | narastający ton | balans | — |
| 18 | 61,09–65,93 | Pamiętaj: kilka sekund adrenaliny może oznaczać tysiące złotych wydatków. | F (★) | Najmocniejsza typografia filmu: **KILKA SEKUND** (pomarańcz) ↔ **TYSIĄCE ZŁOTYCH** (czerwień), połączone znakiem „=”; wraca rachunek z #2 (callback) | jak obok | głęboki akcent na „tysiące” | ★ morał, zapisywalny kadr | 1:08 „A Ty?” |
| 19 | 66,31–69,58 | A jeśli chcesz wiedzieć, ile naprawdę kosztuje Cię Twój samochód, | F→G | Most: rachunek „składa się” w kafel kosztów; tło płynnie przechodzi w petrol aktu aplikacji. Nagłówek CTA #1: **SPRAWDŹ, ILE NAPRAWDĘ KOSZTUJE CIĘ TWÓJ SAMOCHÓD** | **ile naprawdę kosztuje** | miękki whoosh | naturalne przejście | 1:12 pole komentarza |
| 20 | 69,76–72,87 | pobierz moją darmową aplikację mobilną Ile Za Kilometr. | G | Mockup telefonu wjeżdża z subtelnym obrotem 3D (~8°), na ekranie **ikona + nazwa** (i ekran startowy, jeśli dostarczysz); CTA #2: **POBIERZ DARMOWĄ APLIKACJĘ ILEZAKM** (+ badge sklepu tylko po potwierdzeniu) | **darmową** / **Ile Za Kilometr** | 1 UI-click | CTA główne | 1:16 karta app + Google Play |
| 21 | 73,28–82,08 | Kontroluj wydatki, monitoruj spalanie, zapisuj naprawy, planuj miesięczny budżet i ustawiaj przypomnienia o przeglądzie, OC oraz wymianie oleju. | G | **5 ekranów aplikacji zsynchronizowanych ze słowami** (wydatki ≈73,3 / spalanie ≈74,6 / naprawy ≈75,9 / budżet ≈77,2 / przypomnienia ≈78,8–82,0). Przejścia slide w telefonie, podświetlenie kluczowego elementu UI ramką. Przy przypomnieniach — 3 powiadomienia wjeżdżają kolejno: PRZEGLĄD / OC / WYMIANA OLEJU. **Wymaga prawdziwych screenów.** | wydatki / spalanie / naprawy / budżet / przegląd · OC · olej | ciche UI-kliki tylko na zmianę ekranu | wartość aplikacji | 1:20 ekran kosztów, 1:24 powiadomienie |
| 22 | 82,45–88,44 | Zaobserwuj profil Ile Za Kilometr po więcej motoryzacyjnych ciekawostek i praktycznych porad dla kierowców! | G | Telefon odjeżdża, karta profilu z ikoną IleZaKm i przyciskiem **Obserwuj**, który zmienia stan na „Obserwujesz ✓” na słowie „Zaobserwuj”; CTA #3 | **Zaobserwuj** / **ciekawostek** | 1 click | follow | 1:28 karta profilu |
| — | 88,44–88,85 | (koniec) | — | Krótkie wygaszenie, **bez statycznej planszy** | — | wybrzmienie | koniec 0,4 s po słowie | — |

\* Punkt podziału zdania #6/#7 (przecinek bez pauzy) zostanie dociągnięty do słowa po odsłuchu/ASR.

**Rytm:** 22 bity w 88,9 s → średnio 4 s na bit, ale wewnątrz bitów 7, 8, 9, 11, 21 są 2–5 pod-zmian, więc realna zmiana obrazu co ~2–3 s. Żaden layout nie występuje >2 razy z rzędu bez zmiany treści wewnątrz.

**Napisy dolne:** jeden styl przez cały film (karaoke jak w referencji: aktywne słowo w obramowaniu marki, 2–4 słowa/linia), pozycja ~62–70% wysokości ekranu — powyżej dolnych 20% i poza prawym pasem przycisków (prawy margines ≥ 160 px przy 1080). Nagłówki z tabeli to osobne elementy motion designu w górnej połowie, więc nie kolidują z napisami.

---

## 6. Plan techniczny (wymaga Twojej zgody — punkt 18 promptu)

- **Render w kodzie:** cały film jako animacja wektorowa (HTML/Canvas/SVG renderowane klatka po klatce przez Chromium → FFmpeg). To jest „tworzenie złożonych obrazów za pomocą kodu”, więc **pytam o zgodę**. Zaleta: ostrość 4K, pełna edytowalność (projekt = kod + JSON z timingami, wielokrotnego użytku w kolejnych filmach).
- **Audio:** lektor → 48 kHz, normalizacja do −14 LUFS / −1 dBTP (true-peak limiter, bez innej obróbki — plik jest czysty). SFX syntezowane w kodzie (własne, bez licencji). **Muzyka:** nie mam utworu z prawami — podeślij plik albo zrobię oryginalny, minimalistyczny podkład syntetyczny (dużo skromniejszy niż muzyka z biblioteki).
- **Synchronizacja słów do napisów:** model rozpoznawania mowy jest zablokowany przez sieć środowiska (huggingface.co). Opcje: (a) pozwolisz dodać ten host → dokładność słowo-po-słowie ~±30 ms; (b) interpolacja po sylabach wewnątrz fraz między pauzami → ~±100–150 ms, z ręczną korektą.
- **Eksport:** MP4 H.264 High, 1080×1920 @30 fps (jak referencja), ~20 Mb/s, AAC 320 kb/s 48 kHz, Rec.709; master 2160×3840.

---

## 7. Potrzebuję od Ciebie (blokery)

1. **Akceptacja / poprawki beat table** i hooka H3 jako głównego.
2. **Zgoda na render w kodzie** (jak opisano w p. 6).
3. **Format:** faceless (jak referencja) — czy dograsz nagranie z kamery do Layoutów A–C?
4. **Które logo jest aktualne** (zielone z IMG_4515 czy granatowo-cyjanowe z poprzedniego filmu)? Najlepiej plik wektorowy/PNG w wysokiej rozdzielczości.
5. **Prawdziwe zrzuty ekranu / nagranie ekranu aplikacji:** wydatki, spalanie, naprawy/serwis, budżet miesięczny, przypomnienia (przegląd, OC, olej) + ekran główny.
6. Potwierdzenie: **darmowa? Google Play / App Store?** Wszystkie funkcje z lektora istnieją?
7. Decyzje M1 / M2 (przypisy na ekranie — tak/nie).
8. **Muzyka** z prawami (lub zgoda na prosty podkład syntetyczny) i ewentualnie **plik fontu** z poprzedniego filmu.
9. Opcjonalnie: zgoda na dodanie hosta huggingface.co do sieci środowiska (precyzyjne napisy).
