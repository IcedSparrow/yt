# Decyzje i kontrola jakości – „Stuka Ci dwumasa?”

## Decyzje podjęte bez pytania
| # | Decyzja | Dlaczego |
|---|---|---|
| D1 | Lektor użyty w całości, bez cięć i zmian tempa. Film trwa 2:25. | Brief: „ulepszony plik głosu – użyj bez zmian”. W pliku nie było pomyłek ani długich pauz (0,2–0,7 s). |
| D2 | Na głos tylko wzmocnienie, fade 10 ms i limiter true-peak (szczyt ≤ −1,5 dBFS). | Bez limitera −14 LUFS dałoby przesterowanie: surówka ma szczyt −0,7 dBFS przy −24 LUFS. |
| D3 | Branding z tego briefu: Montserrat, Inter, #FF6A1A, #2ED3A0, #FF3B3B. | To jest inny branding niż w poprzednich filmach (Barlow, #EDA63F). Brief ma pierwszeństwo. |
| D4 | Wszystkie grafiki rysowane w kodzie jako 2.5D i line-art. Bez zdjęć i bez AI. | Zgoda w odpowiedzi „jak poprzednio w estetycznej animacji motion grafik”. Nie było zdjęć, a portfel Composio był pusty. |
| D5 | Przejścia tylko jako przenikanie z rozmyciem (0,45 s). Bez pikselizacji z referencji. | Twarde zasady: spokojne, eleganckie przejścia. |
| D6 | Ramka „WRÓG: ???” od „nawyk” (0:10) do „wróg” (1:04), potem „DUSZENIE SILNIKA”. Znika po redukcji. | Otwarta pętla z referencji („NA KOŃCU: ???”) przeniesiona na Twój tekst. |
| D7 | Hooki B i C trwają 5,5 s, nie 4 s. | „posłuchaj!” kończy się w 5,42 s. Krótszy klip urwałby zdanie, a fala w hooku B ma stanąć na tym słowie. |
| D8 | Zielona strefa na zegarze przy „zredukuj bieg”: ok. 1800–3200 obr./min, bez liczb w podpisie („ZDROWE OBROTY”). | Ilustracja „zielonej strefy” z briefu. Dokładny zakres zależy od silnika, dlatego nie podaję go jako liczby. |
| D9 | Strefa „DUSZENIE” na zegarze: 0–1500 obr./min. | Wizualizacja: wskazówka stoi na 1200 z Twojego tekstu. |
| D10 | Na karcie porównania plusy dwumasy pokazane od razu (mniej drgań, komfort, ochrona skrzyni). Minusy sztywnego koła pojawiają się na słowach. | Wszystkie trzy wynikają z Twojego tekstu z 0:29–0:36 i 1:36–1:40. |
| D11 | Cytat „„Przecież jeżdżę ekonomicznie”” przekreślony na słowie „ekonomicznie”. | To parafraza Twojego zdania „wydaje Ci się, że jeździsz ekonomicznie”. |
| D12 | Komentarz wpisuje „Wymieniałem za … zł”. Bez nazw użytkowników, liczników i serduszek. | Zgodnie z briefem, bez symulowanych statystyk. |
| D13 | Telefon pokazuje tylko logo, nazwę i „DARMOWA”, a pod nim jest podpis „Makieta poglądowa”. Funkcje są na kartach obok, nazwane dokładnie jak w skrypcie. | Twoja odpowiedź „jak poprzednio”. Nie wymyślam interfejsu aplikacji. |
| D14 | Muzyka: własny minimalistyczny podkład ambient/tech, 90 BPM, A-moll, ok. 17 dB pod głosem, z duckingiem. Przycicha na „największy wróg”. | Brief: cicho pod głosem. Nie ma problemu z licencjami. |
| D15 | Wersja z SFX ma 49 zdarzeń, wszystkie wyraźnie pod głosem. Na dwa słowa „stukot” daje delikatny metaliczny stuk. | Brief: SFX jako druga wersja, jeden dźwięk na animację. |
| D16 | Ostatnia klatka: logo, „Zaobserwuj @IleZaKm” z podkreśleniem i podtytuł „Motoryzacyjne ciekawostki i praktyczne porady”. | Połączenie tego briefu z wcześniej zaakceptowanym stylem CTA. |
| D17 | Słowa kluczowe w napisach mają kolor sceny: pomarańcz domyślnie, czerwony w scenach o kosztach i zużyciu, zielony w rozwiązaniach. | Brief: słowo kluczowe w kolorze tego, co jest na ekranie. |

## Przejście kontrolne 1 (render całości, przegląd co 1 s + klatki w pełnym rozmiarze)
| Znalezione | Poprawka |
|---|---|
| Scena „USZKODZONA” wchodziła w 5,15 s, w środku słowa „posłuchaj!” (4,62–5,42). Pigułka „NA PEWNO DWUMASA?” była widoczna za krótko. | Zmiana sceny przesunięta na 5,42 s, czyli na koniec słowa. |
| 0:16: ok. 0,4 s pustego ekranu, zanim zaczął się rysunek koła jednomasowego. | Rysowanie startuje razem ze sceną (16,1 s). |
| 0:40: prawie sekunda pustego ekranu przed pierwszą kartą objawów. | Od początku sceny widać 4 przerywane ramki, które karty potem wypełniają. |
| 1:44: „ZAPAMIĘTAJ” pojawiało się na wygaszanej karcie porównania (nakładanie się). | Scena zaczyna się w 103,95 s, a słowo wjeżdża po zakończeniu przejścia. |
| Karty objawów, lista kontrolna, porównanie, karty funkcji, pole komentarza i rząd dni dochodziły do x = 970–972, w strefę przycisków TikToka/Reels. | Wszystko w dolnej połowie kończy się najdalej na x ≈ 950. |

## Przejście kontrolne 2 (render po poprawkach, klatki na każdym przejściu scen + pomiary)
| Sprawdzone | Wynik |
|---|---|
| Synchronizacja lektora (korelacja z oryginałem na początku, w środku i na końcu: 1 s, 70 s, 140 s) | Przesunięcie 1 ms w każdym miejscu, bez dryfu. |
| Koniec filmu | Ostatnie słowo kończy się w 144,62 s, film w 145,03 s, czyli 0,41 s po słowie. |
| Głośność | FINAL i wersja z SFX: −14,2 / −14,3 LUFS, szczyt −1,4 dBFS. Hooki 5,5 s: −12,8 LUFS, bo to krótki fragment samego gęstego głosu. |
| Przejścia scen (28 klatek w momentach zmian) | Czyste przenikanie z rozmyciem, bez nakładających się tekstów. Poprawki z przejścia 1 potwierdzone. |
| **Znalezione:** na zmianie sceny słowo kluczowe w napisie brało kolor następnej sceny (np. „ekonomicznie.” było zielone zamiast czerwonego). | Kolor liczony z chwili, w której pojawia się grupa napisu. Wersje z napisami wyrenderowane ponownie. |
| Napisy | Ta sama pozycja przez cały film (y = 1420), poza dolnymi 20%, nigdy na grafice. Tekst zgodny ze skryptem, 128 grup po 1–4 słowa. |
| Prawa krawędź / dolne 20% | Puste. |
