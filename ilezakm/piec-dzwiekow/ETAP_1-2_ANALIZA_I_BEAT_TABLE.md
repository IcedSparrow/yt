# „5 dźwięków samochodu, których nigdy nie powinieneś ignorować” – Etap 1–2

## 1. Analiza materiałów

| Plik | Co to jest | Parametry |
|---|---|---|
| `c0f9f928-ElevenLabs_…Adam….mp3` | Lektor (ElevenLabs „Adam”) | 86,75 s, mono 44,1 kHz, −22,4 LUFS, szczyt −0,4 dBFS |
| `92ec0aa1-snaptik_…v3.mp4` | **Cudzy film z TikToka na ten sam temat** – traktuję go jako referencję | 576×1024, 89,9 s, 30 kl./s |

### ⚠️ Najważniejsze: nie ma nagrania z kamerą
Prompt zakłada, że Twoje nagranie z kamery jest widoczne w każdej klatce (Layouty A–H, korekcja koloru twarzy, PiP). Nie dostałem jednak takiego pliku. Mam tylko lektora i cudzy film, a w nim nie ma Twojej twarzy (to 3D, zdjęcia i grafika). Cudzego nagrania nie mogę użyć jako Twojego. Dwie drogi – pytanie 1 na końcu.

### Lektor – transkrypcja (faster-whisper medium)
Zgadza się ze scenariuszem słowo w słowo. Tempo jest dynamiczne: przerwy między zdaniami trwają tylko 0,2–0,6 s.
Problem: brakuje miejsca, żeby widz usłyszał przykładowy dźwięk usterki bez nakładania go na słowa.
**Propozycja:** po zdaniu otwierającym każdą usterkę wstawiam ok. 1,0 s ciszy w ścieżce lektora. Głosu nie przyspieszam ani nie tnę, a słowa się nie zmieniają. W tej sekundzie gra sam dźwięk usterki z falą. Film wydłuży się z 86,8 s do ok. 92 s (pytanie 2).

### Referencja (cudzy film, ten sam temat)
Fotorealistyczne rendery 3D (koło, hamulec, zawieszenie), wtrącone zdjęcia, nagłówki u góry („TO ŁOŻYSKO KOŁA”), pasek „NAJDROŻSZY:” śledzący usterki, zegar temperatury, karty kosztów „kilkaset zł”.
Inspiruję się wyłącznie poziomem wykonania i rytmem. Nie kopiuję treści, kolejności, haseł, kwot ani układu ich paska.

### Fact-check scenariusza
| Zdanie | Ocena |
|---|---|
| Metaliczny pisk przy hamowaniu → zużyte klocki | ✅ Wiele klocków ma metalowy wskaźnik zużycia, który piszczy. Dalsza jazda = metal o tarczę → wymiana tarcz. |
| Buczenie narasta z prędkością i zmienia się na zakrętach → łożysko koła | ✅ Klasyczny objaw. Podobnie mogą brzmieć opony, więc dodaję „MOŻLIWE ZUŻYCIE ŁOŻYSKA” i nie wskazuję strony. |
| Cykanie przy ruszaniu na skręconych kołach → przegub | ✅ Typowo zewnętrzny przegub homokinetyczny. |
| Pisk spod maski na zimnym → pasek osprzętu lub napinacz | ✅ To pasek wielorowkowy (osprzęt), nie rozrząd – pilnuję tego na grafice. |
| Syk, słodki zapach, para → płyn chłodniczy | ✅ Glikol ma słodkawy zapach. Instrukcja (zatrzymaj, wyłącz, nie odkręcaj gorącego korka) jest poprawna. |
| „Kilka tysięcy złotych” / „kosztowny remont” | ✅ Bez konkretnych kwot – na kartach tylko „NAWET TYSIĄCE ZŁOTYCH”, zgodnie ze scenariuszem. |

Nie znalazłem błędu merytorycznego.

## 2. Narzędzia – co mogę zrobić naprawdę

| Element | Jak | Uwagi |
|---|---|---|
| Animacje techniczne (hamulec, łożysko, przegub, pasek, chłodzenie, radio) | **Własne, renderowane w kodzie** (jak w filmie o dieslu), ale w wersji 2.5D „premium”: metaliczne gradienty, refleksy, cienie, przekroje, ruch kamery | Poprawne technicznie, bo każdą część rysuję sam. To nie jest prawdziwe 3D z silnika renderującego. |
| Realistyczne zdjęcia / przebitki (auto w trasie, koło w ruchu, komora silnika, para spod maski, laweta) | Generatory AI dostępne przez Twoje konto Composio (Gemini / fal.ai) | **Płatne z Twojego portfela** (szacunek niżej). Generatory często mylą budowę części, dlatego używam ich tylko do ujęć „klimatycznych”, a nie do wyjaśniania mechaniki. Zgodnie z Twoją zasadą pytam przed obrazem udającym zdjęcie. |
| 5 dźwięków usterek | Synteza w kodzie (pisk, buczenie z prędkością, klik-klik zsynchronizowany z przegubem, pisk paska, syk) | Darmowe i w pełni zsynchronizowane. Fala na ekranie jest liczona z prawdziwego sygnału audio. |
| Muzyka | Własny podkład syntezowany, wyciszany pod dźwiękami usterek | Wersja z muzyką i bez – zgodnie z listą materiałów |

**Szacunek kosztu AI (jeśli się zgodzisz):** ok. 10 zdjęć 2K × ~0,05–0,13 $ ≈ 1 $ oraz ewentualnie 5–6 klipów wideo × 5 s × ~0,10 $/s (1080p) ≈ 3 $. Razem około **4–5 $**. Wygenerowane ujęcia oznaczę na ekranie jako „wizualizacja poglądowa”.

## 3. Kierunek kreatywny

- **Branding:** stary, spójny z poprzednimi filmami (grafitowe studio, pomarańcz `#EDA63F` jako jedyny akcent, czerwień `#E5484D` oszczędnie do ostrzeżeń, w części o aplikacji turkus `#2CC6EE`). Fonty: Barlow Condensed oraz JetBrains Mono do danych technicznych.
- **System pięciu usterek:**
  - u góry stały tracker: 5 segmentów `01 02 03 04 05` (aktywny świeci, wykonane gasną z ptaszkiem, „05” od początku oznaczone jako „najdroższy?”);
  - każda usterka ma ten sam szablon: numer `01 / 05` + nazwa podzespołu + nagłówek dźwięku + panel z falą dźwiękową + wizualizacja części + etykieta „MOŻLIWE …”.
- **Fala dźwiękowa:** jeden spójny element (panel „DIAGNOSTYKA DŹWIĘKU”), który reaguje na rzeczywiście grany dźwięk.
- **Przejścia:** obrót tarczy → obrót koła (01→02), obrót piasty → obrót półosi (02→03), obrót przegubu → koło pasowe (03→04), pasek → wentylator chłodnicy (04→05). Każde przejście ma swoje uzasadnienie.
- **Napisy:** jedno stałe miejsce nad dolnymi 20%, z dala od prawej strefy przycisków, 2–4 słowa, kolor słowa-klucza = akcent.

### Hooki (4 s)
- **A – Automotive Warning (rekomendowany, w głównym montażu):** sylwetka auta w przekroju technicznym. Na niej 5 punktów zapala się po kolei: hamulec, łożysko, przegub, pasek, chłodzenie. U góry fala dźwiękowa, gigantyczna „5”, „DŹWIĘKÓW, KTÓRYCH NIE WOLNO IGNOROWAĆ”. Działa bez dźwięku.
- **B – Mechanical Sound Reveal:** makro tarczy i klocka + pisk + fala → „5 DŹWIĘKÓW”.
- **C – Financial Danger:** uszkodzona głowica/uszczelka (wizualizacja) + karta kosztów rosnąca do „TE DŹWIĘKI MOGĄ KOSZTOWAĆ CIĘ TYSIĄCE”.

## 4. Beat table

Czas „VO” = plik lektora. Czas „film” = po wstawieniu 5 przerw po 1,0 s (pytanie 2).
Layouty bez nagrania z kamery (wariant „lektor + animacja”) – jeśli dośleś nagranie, w tych samych miejscach wchodzi Twój kadr (A/B/C/D).

| # | VO (s) | Film (s) | Wypowiedź | Layout | Główny obraz / animacja | Motion graphics / napis | Przejście | SFX | Cel |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 0,00–3,90 | 0,00–3,90 | Pięć dźwięków samochodu, których nigdy nie powinieneś ignorować | E | Hook A: przekrój auta, 5 punktów zapala się po kolei | **„5”** + „DŹWIĘKÓW, KTÓRYCH NIE WOLNO IGNOROWAĆ”, fala u góry | – (od 1. klatki) | niski hit 0,0, tiki punktów | Zatrzymać widza, temat bez dźwięku |
| 2 | 4,26–7,00 | 4,26–7,00 | Zapisz ten film, zanim któryś usłyszysz w trasie | E | Auto „jedzie” (przesuwający się asfalt), punkty gasną | ikona zakładki „ZAPISZ” rysuje się i wypełnia | płynne odsunięcie kamery | miękki klik zapisu | Zapis = retencja |
| 3 | 7,14–10,48 | 7,14–10,48 | Piąty może kosztować Cię nawet kilka tysięcy złotych | F | Punkt „05” (chłodzenie) pulsuje na czerwono | karta „05 / ???” → **„NAWET TYSIĄCE ZŁOTYCH”** | zoom na punkt 05 | narastający ton napięcia | Obietnica – trzyma do końca |
| 4 | 10,62–13,72 | 10,62–13,72 | Pierwszy – metaliczny pisk podczas hamowania | E | Koło → przekrój: tarcza, zacisk, klocki, zacisk dociska | tracker 01, „01 / 05 HAMULCE”, **„METALICZNY PISK”** | obrót koła → przekrój | swoosh | Wejście w usterkę 1 |
| 5 | – | 13,72–14,72 | (przerwa) | E | Klocek dociska, wskaźnik zużycia trze o tarczę | fala reaguje na pisk | – | **DŹWIĘK 01: pisk** | Widz słyszy objaw |
| 6 | 14,24–16,54 | 15,24–17,54 | Może oznaczać zużyte klocki hamulcowe | C | Porównanie: nowy klocek vs zużyty, warstwa cierna maleje | **„KLOCKI HAMULCOWE”**, miarka grubości | split | tik | Wyjaśnienie |
| 7 | 16,92–17,80 | 17,92–18,80 | Zignorujesz go? | C | Zużyty klocek – metal płytki dotyka tarczy | „?” | – | cichy zgrzyt | Napięcie |
| 8 | 18,18–21,02 | 19,18–22,02 | Zamiast samych klocków możesz wymieniać również tarcze | F | Tarcza z rowkami / przegrzaniem (wizualizacja) | karta „KLOCKI” → „KLOCKI + TARCZE”, pasek kosztu rośnie (bez kwot) | – | 2 tiki, wzrost | Kontrast: drobiazg → koszty |
| 9 | 21,66–26,20 | 22,66–27,20 | Drugi – buczenie, które narasta wraz z prędkością i zmienia się na zakrętach | E | Tarcza obraca się → koło w ruchu → przekrój piasty i łożyska, kulki toczą się | tracker 02, „02 / 05 ŁOŻYSKO KOŁA”, **„BUCZENIE”**, prędkościomierz 0→120; przy „zakrętach” schemat auta w łuku, obciążenie przenosi się na koła zewnętrzne | match-cut obrotu | swoosh | Usterka 2 |
| 10 | – | 27,20–28,20 | (przerwa) | E | Łożysko kręci się, fala rośnie z prędkością | fala | – | **DŹWIĘK 02: buczenie narastające** | Widz słyszy |
| 11 | 26,60–29,46 | 28,60–31,46 | To charakterystyczny objaw zużytego łożyska koła | D | Zbliżenie na bieżnię – zaznaczone miejsce zużycia | **„ŁOŻYSKO KOŁA”**, „MOŻLIWE ZUŻYCIE ŁOŻYSKA” | zoom | tik | Nazwanie przyczyny |
| 12 | 29,46–33,60 | 31,46–35,60 | Trzeci – cykanie podczas ruszania na skręconych kołach | E | Widok z góry: auto rusza na skręconych kołach → przekrój przegubu, kulki w bieżniach | tracker 03, „03 / 05 PRZEGUB”, **„CYKANIE NA SKRĘCIE”** | obrót piasty → obrót półosi | swoosh | Usterka 3 |
| 13 | – | 35,60–36,60 | (przerwa) | E | Przegub obraca się, klik przy każdym przeskoku kulki | fala impulsowa | – | **DŹWIĘK 03: klik-klik-klik** (synchron z ruchem) | Widz słyszy |
| 14 | 33,86–36,12 | 36,86–39,12 | Prawdopodobnie odzywa się zużyty przegub | D | Osłona gumowa pęknięta, luzy w przegubie | **„PRZEGUB”**, „MOŻLIWE ZUŻYCIE PRZEGUBU”, linie techniczne | – | tik | Przyczyna |
| 15 | 36,40–38,28 | 39,40–41,28 | Nie czekaj, aż skończy się holowaniem! | F | Minimalistyczna laweta z autem przejeżdża | ikona lawety + akcent „$” | przesunięcie w bok | miękki whoosh | Konsekwencja |
| 16 | 38,74–42,60 | 41,74–45,60 | Czwarty – pisk spod maski, szczególnie na zimnym silniku | E | Komora silnika → układ paska: wał, alternator, pompa, klimatyzacja, napinacz, rolki | tracker 04, „04 / 05 PASEK OSPRZĘTU”, **„PISK SPOD MASKI”**, ikona „ZIMNY SILNIK” | koło pasowe = przegub (match-cut obrotu) | swoosh | Usterka 4 |
| 17 | – | 45,60–46,60 | (przerwa) | E | Pasek ślizga się na kole pasowym (rowki migają) | fala | – | **DŹWIĘK 04: pisk paska** | Widz słyszy |
| 18 | 42,74–45,94 | 46,74–49,94 | Winowajcą może być pasek osprzętu lub jego napinacz | D | Dwa oznaczenia: pasek (poślizg) i napinacz (drgania ramienia) | **„PASEK OSPRZĘTU”**, **„NAPINACZ”** | – | 2 tiki | Dwie możliwe przyczyny |
| 19 | 46,00–49,82 | 50,00–53,82 | I piąty – syk spod maski, słodki zapach albo para | E (mocniejsza oprawa) | Sylwetka auta, para spod maski (AI-klip lub animacja) → układ chłodzenia | tracker 05 (czerwony), „05 / 05 UKŁAD CHŁODZENIA”, **„SYK I PARA”**, ikony: syk / zapach / para | ciemne cięcie, uspokojenie | niski hit | Kulminacja |
| 20 | – | 53,82–54,82 | (przerwa) | E | Kropla i para z przewodu | fala szumowa | – | **DŹWIĘK 05: syk** | Widz słyszy |
| 21 | 50,32–52,28 | 54,32–56,28 | To może być wyciek płynu chłodniczego | D | Obieg: chłodnica, przewody, zbiornik wyrównawczy, przepływ, miejsce wycieku | **„WYCIEK PŁYNU”**, „MOŻLIWY WYCIEK PŁYNU CHŁODNICZEGO” | – | tik | Przyczyna |
| 22 | 52,62–53,90 | 56,62–57,90 | Jeśli silnik się przegrzewa | E | Wskaźnik temperatury C→H, kontrolka płynu (czerwona) | **„PRZEGRZANIE SILNIKA”** (bez liczb) | – | subtelny sygnał | Ostrzeżenie |
| 23 | 54,38–55,64 | 58,38–59,64 | bezpiecznie się zatrzymaj | G | Karta 01 | „01 BEZPIECZNIE SIĘ ZATRZYMAJ” | karty wchodzą po kolei | klik | Bezpieczeństwo |
| 24 | 55,70–56,30 | 59,70–60,30 | wyłącz go | G | Karta 02 | „02 WYŁĄCZ SILNIK” | – | klik | |
| 25 | 56,38–58,38 | 60,38–62,38 | i nie odkręcaj gorącego korka | G | Karta 03 (korek przekreślony, bez pokazywania odkręcania) | **„03 NIE ODKRĘCAJ GORĄCEGO KORKA”** | – | klik | |
| 26 | 58,38–61,44 | 62,38–65,44 | Przegrzanie może skończyć się kosztownym remontem! | F | Głowica + uszczelka (wizualizacja poglądowa) | „KOSZTOWNY REMONT SILNIKA” → **„NAWET TYSIĄCE ZŁOTYCH”** (spina obietnicę z hooka) | – | niski hit | Domknięcie obietnicy |
| 27 | 61,78–64,96 | 65,78–68,96 | Pamiętaj, głośniejsze radio nie naprawi samochodu! | własny | Pokrętło głośności kręci się, pasek głośności rośnie, w tle wraca cichy dźwięk usterki | **„GŁOŚNIEJSZE RADIO ≠ NAPRAWIONY SAMOCHÓD”**, głośnik przekreślony | – | kliknięcia pokrętła + cichy pisk w tle | Zapadający w pamięć moment |
| 28 | 65,38–67,74 | 69,38–71,74 | A żeby mieć wydatki i serwis pod kontrolą | H | Przejście z kosztów do aplikacji | **„TWOJE AUTO. TWOJE WYDATKI. TWOJA KONTROLA.”** | zmiana tła na petrol | swoosh | Most do aplikacji |
| 29 | 67,94–71,18 | 71,94–75,18 | pobierz moją darmową aplikację mobilną Ile Za Kilometr | H | Logo IleZaKm | **„POBIERZ DARMOWĄ APLIKACJĘ ILEZAKM”** | – | ding | |
| 30 | 71,50–73,64 | 75,50–77,64 | Zapisuj naprawy, monitoruj spalanie | H | Karta funkcji: NAPRAWY → SPALANIE | ikony + nazwy funkcji | karty przesuwają się | tiki | Funkcje zsynchronizowane ze słowami |
| 31 | 73,98–76,72 | 77,98–80,72 | kontroluj koszty utrzymania auta, planuj budżet | H | KOSZTY → BUDŻET | – | – | tiki | |
| 32 | 76,72–80,44 | 80,72–84,44 | i ustawiaj przypomnienia o przeglądzie, OC oraz wymianie oleju | H | 3 przypomnienia: PRZEGLĄD, OC, OLEJ | – | – | 3 cichy ding | |
| 33 | 80,88–86,58 | 84,88–91,58 | Zaobserwuj profil Ile Za Kilometr po więcej… porad dla kierowców! | CTA | Karta marki: logo, **„Zaobserwuj IleZaKm”**, „Motoryzacyjne ciekawostki i praktyczne porady dla kierowców.”, animowana ikona obserwowania | – | – | niski hit + klik | Stały, rozpoznawalny CTA |
| – | – | **≈ 92,0** | koniec 0,4 s po ostatnim słowie | | | | | | |

## 5. Pytania przed storyboardem

1. **Nagranie z kamery:** prompt wymaga Twojej twarzy w każdej klatce, ale takiego pliku nie dostałem (mp4 to cudzy film o tym samym temacie). Dosyłasz nagranie, czy robię wersję „lektor + animacje” jak film o dieslu?
2. **Przerwy na dźwięki:** czy mogę wstawić ok. 1 s przerwy po każdym zdaniu otwierającym usterkę, żeby było słychać dźwięk usterki? Film wydłuży się do ok. 92 s.
3. **Realistyczne ujęcia AI (płatne z Twojego konta Composio, ok. 4–5 $):** auto w trasie, koło w ruchu, komora silnika, para spod maski, laweta – oznaczone jako „wizualizacja poglądowa”. Zgoda? Jeśli nie, wszystko robię w kodzie (styl techniczny, bez zdjęć).
4. **Aplikacja:** ten prompt mówi „bez fałszywego interfejsu, tylko karty funkcji”. Przy dieslu zgodziłeś się na makiety z przykładowymi danymi. Co teraz: karty funkcji czy makiety telefonu?
5. **Hook:** A do głównego montażu (B i C jako osobne klipy)?
