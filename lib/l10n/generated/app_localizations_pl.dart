// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appName => 'MediaConvert';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Anuluj';

  @override
  String get close => 'Zamknij';

  @override
  String get retry => 'Ponów';

  @override
  String get delete => 'Usuń';

  @override
  String get rename => 'Zmień nazwę';

  @override
  String get share => 'Udostępnij';

  @override
  String get save => 'Zapisz';

  @override
  String get skip => 'Pomiń';

  @override
  String get next => 'Dalej';

  @override
  String get open => 'Otwórz';

  @override
  String get notNow => 'Nie teraz';

  @override
  String get loading => 'Wczytywanie…';

  @override
  String get unknownValue => 'Nieznane';

  @override
  String get navHome => 'Start';

  @override
  String get navDownloads => 'Pobrane';

  @override
  String get navConvert => 'Konwertuj';

  @override
  String get navLibrary => 'Biblioteka';

  @override
  String get navSettings => 'Ustawienia';

  @override
  String get splashTagline => 'Pobieraj i konwertuj. Lokalnie.';

  @override
  String get splashPreparing => 'Przygotowywanie aplikacji…';

  @override
  String get onb1Title => 'Wszystkie źródła w jednym miejscu';

  @override
  String get onb1Body =>
      'Wklej lub udostępnij link z YouTube, Instagrama, Facebooka, TikToka, X albo bezpośredni adres pliku – MediaConvert sam rozpozna platformę.';

  @override
  String get onb2Title => 'Pobieranie i konwersja';

  @override
  String get onb2Body =>
      'Zapisuj dozwolone pliki i konwertuj audio oraz wideo do MP3, M4A, FLAC, MP4, WEBM i innych – z przycinaniem, kompresją i wyborem rozdzielczości.';

  @override
  String get onb3Title => 'Prywatność i lokalne przetwarzanie';

  @override
  String get onb3Body =>
      'Konwersja odbywa się w całości na Twoim telefonie. Pliki nigdy nie są wysyłane na serwer, a konto nie jest potrzebne.';

  @override
  String get onb4Title => 'Za darmo, z opcjonalnymi nagrodami';

  @override
  String get onb4Body =>
      'Codziennie dostajesz darmowe pobranie. Potrzebujesz więcej? Obejrzyj dobrowolnie reklamę i zdobądź dodatkowy kredyt. Konwersja własnych plików jest zawsze bezpłatna.';

  @override
  String get onbStart => 'Zaczynamy';

  @override
  String get homeHeadline => 'Pobieraj i\nkonwertuj media';

  @override
  String get homeSubtitle => 'Wklej link albo udostępnij go do MediaConvert.';

  @override
  String get homePasteHint => 'Wklej link…';

  @override
  String get homePaste => 'Wklej';

  @override
  String get homeAnalyze => 'Analizuj link';

  @override
  String homeDetected(String platform) {
    return 'Wykryto: $platform';
  }

  @override
  String get homeSupportedPlatforms => 'Obsługiwane źródła';

  @override
  String get homeLocalConvertTitle => 'Konwertuj pliki lokalne';

  @override
  String get homeLocalConvertBody => 'Offline, za darmo, bez reklam';

  @override
  String get homeRecent => 'Ostatnie pliki';

  @override
  String get homeRecentEmpty =>
      'Tutaj pojawią się pobrane i przekonwertowane pliki.';

  @override
  String homeFreeLimitInfo(int remaining, int perDay) {
    return 'Darmowe pobrania na dziś: $remaining z $perDay';
  }

  @override
  String get homeGetCredit => 'Zdobądź kredyt';

  @override
  String creditsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kredytu',
      many: '$count kredytów',
      few: '$count kredyty',
      one: '1 kredyt',
      zero: 'Brak kredytów',
    );
    return '$_temp0';
  }

  @override
  String get seeAll => 'Wszystkie';

  @override
  String get platformYoutube => 'YouTube';

  @override
  String get platformInstagram => 'Instagram';

  @override
  String get platformFacebook => 'Facebook';

  @override
  String get platformTiktok => 'TikTok';

  @override
  String get platformTwitter => 'X / Twitter';

  @override
  String get platformDirect => 'Link bezpośredni';

  @override
  String get platformLocal => 'Plik lokalny';

  @override
  String get contentVideo => 'Film';

  @override
  String get contentShort => 'Short';

  @override
  String get contentReel => 'Rolka';

  @override
  String get contentPost => 'Post';

  @override
  String get contentPhoto => 'Zdjęcie';

  @override
  String get contentCarousel => 'Karuzela';

  @override
  String get contentStory => 'Relacja';

  @override
  String get contentTweet => 'Wpis';

  @override
  String get contentFile => 'Plik';

  @override
  String get previewTitle => 'Podgląd materiału';

  @override
  String get previewAnalyzing => 'Analizowanie linku…';

  @override
  String get previewAuthor => 'Autor';

  @override
  String get previewDuration => 'Czas trwania';

  @override
  String get previewSize => 'Rozmiar';

  @override
  String previewEstimatedSize(String size) {
    return 'Szacowany rozmiar: $size';
  }

  @override
  String get previewType => 'Typ';

  @override
  String get previewTypeVideo => 'Wideo';

  @override
  String get previewTypeAudio => 'Audio';

  @override
  String get previewFormat => 'Format';

  @override
  String get previewQuality => 'Jakość';

  @override
  String get previewFileName => 'Nazwa pliku';

  @override
  String previewOriginal(String ext) {
    return 'Oryginał ($ext)';
  }

  @override
  String get previewCostFree => 'Wykorzystuje dzisiejsze darmowe pobranie';

  @override
  String previewCost(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kredytu',
      many: '$count kredytów',
      few: '$count kredyty',
      one: '1 kredyt',
    );
    return 'Koszt: $_temp0';
  }

  @override
  String get previewNoCredits =>
      'Brak kredytów. Obejrzyj dobrowolnie reklamę, aby odblokować kolejne pobranie.';

  @override
  String get previewDownload => 'Pobierz';

  @override
  String get previewUnlock => 'Odblokuj reklamą';

  @override
  String get previewRightsConfirm =>
      'Jestem właścicielem pliku lub mam prawo go pobrać.';

  @override
  String get previewRestrictedTitle => 'Pobieranie niedostępne';

  @override
  String restrictedTerms(String platform) {
    return '$platform nie pozwala na pobieranie materiałów przez aplikacje zewnętrzne. MediaConvert przestrzega tych zasad i ich nie obchodzi.';
  }

  @override
  String get restrictedPrivate =>
      'Materiał jest prywatny, wymaga zalogowania lub nie jest publicznie dostępny.';

  @override
  String get restrictedRemoved =>
      'Materiał został usunięty lub nie jest już dostępny.';

  @override
  String get restrictedUnsupportedContent =>
      'Ten link nie prowadzi bezpośrednio do pliku multimedialnego (np. jest to strona WWW).';

  @override
  String get previewOpenInApp => 'Otwórz oryginał';

  @override
  String get previewImportFile => 'Importuj pobrany plik';

  @override
  String get hintYoutube =>
      'Twórcy mogą pobrać własne filmy w YouTube Studio. Zaimportuj taki plik, aby go przekonwertować.';

  @override
  String get hintInstagram =>
      'Niektóre publiczne rolki można zapisać przyciskiem „Pobierz” w Instagramie. Zaimportuj zapisany plik, aby go przekonwertować.';

  @override
  String get hintFacebook =>
      'Własne filmy pobierzesz opcją „Pobierz film” w Facebooku – potem zaimportuj plik tutaj.';

  @override
  String get hintTiktok =>
      'Użyj „Zapisz film” w TikToku (jeśli twórca na to pozwala). Plik zachowuje znak wodny TikToka – potem zaimportuj go tutaj.';

  @override
  String get hintTwitter =>
      'Własne multimedia pobierzesz w X przez „Pobierz archiwum swoich danych” i zaimportujesz tutaj.';

  @override
  String get qualitySource => 'Jakość źródła';

  @override
  String get qualityLossless => 'Bezstratna';

  @override
  String get qualityOriginal => 'Oryginalna';

  @override
  String qualityKbps(int kbps) {
    return '$kbps kb/s';
  }

  @override
  String qualityHeight(int height) {
    return '${height}p';
  }

  @override
  String get upsampleWarning =>
      'Bitrate wyższy niż w źródle nie poprawi jakości – zwiększy jedynie rozmiar pliku.';

  @override
  String get previewQueued => 'Dodano do pobierania';

  @override
  String get previewWaitingForCredit =>
      'Zapisano w Pobranych – odblokuj, gdy zdobędziesz kredyt.';

  @override
  String get previewImageNoConversion =>
      'Obrazy są zapisywane w oryginalnym formacie.';

  @override
  String get previewNoConversionEngine =>
      'Konwersja nie jest dostępna na tym urządzeniu.';

  @override
  String get rewardDialogTitle => 'Odblokuj dodatkowe pobranie';

  @override
  String get rewardDialogBody =>
      'Obejrzyj reklamę, aby otrzymać 1 dodatkowy kredyt pobierania.';

  @override
  String get rewardDialogWatch => 'Obejrzyj reklamę';

  @override
  String get rewardEarned => 'Kredyt dodany. Dziękujemy!';

  @override
  String get rewardDismissed =>
      'Reklama została zamknięta przed końcem – kredyt nie został przyznany.';

  @override
  String get rewardNotAvailable =>
      'Reklama jest teraz niedostępna. Spróbuj ponownie później.';

  @override
  String get rewardFailedToShow =>
      'Nie udało się wyświetlić reklamy. Spróbuj ponownie później.';

  @override
  String get rewardBusy => 'Reklama jest już wyświetlana.';

  @override
  String get rewardAdsDisabled => 'Reklamy nie są dostępne w tej wersji.';

  @override
  String get rewardConsentRequired =>
      'Przy obecnych ustawieniach prywatności nie można wyświetlić reklamy. Możesz je zmienić w Ustawieniach.';

  @override
  String get rewardMaxReached => 'Masz już maksymalną liczbę kredytów.';

  @override
  String get downloadsTitle => 'Pobrane';

  @override
  String get sectionActive => 'Aktywne';

  @override
  String get sectionQueue => 'Kolejka';

  @override
  String get sectionCompleted => 'Zakończone';

  @override
  String get sectionFailed => 'Nieudane i anulowane';

  @override
  String get downloadsEmpty =>
      'Brak pobrań. Przeanalizuj link na ekranie głównym.';

  @override
  String get statusPending => 'Oczekuje';

  @override
  String get statusWaitingForReward => 'Czeka na kredyt';

  @override
  String get statusQueued => 'W kolejce';

  @override
  String get statusDownloading => 'Pobieranie';

  @override
  String get statusConverting => 'Konwersja';

  @override
  String get statusPaused => 'Wstrzymane';

  @override
  String get statusCompleted => 'Zakończone';

  @override
  String get statusFailed => 'Błąd';

  @override
  String get statusCancelled => 'Anulowane';

  @override
  String get actionPause => 'Wstrzymaj';

  @override
  String get actionResume => 'Wznów';

  @override
  String get actionCancel => 'Anuluj';

  @override
  String get actionRetry => 'Ponów';

  @override
  String get actionRemove => 'Usuń';

  @override
  String get actionUnlock => 'Odblokuj';

  @override
  String get clearFinished => 'Wyczyść zakończone';

  @override
  String speedEta(String speed, String eta) {
    return '$speed • pozostało $eta';
  }

  @override
  String bytesOf(String done, String total) {
    return '$done z $total';
  }

  @override
  String convertingPercent(int percent) {
    return 'Konwersja… $percent%';
  }

  @override
  String get savingFile => 'Zapisywanie…';

  @override
  String get waitingNetwork => 'Oczekiwanie na sieć';

  @override
  String get errUnsupportedUrl => 'Ten link nie jest obsługiwany.';

  @override
  String get errInvalidUrl => 'To nie jest prawidłowy link.';

  @override
  String get errInsecureUrl => 'Dozwolone są tylko bezpieczne linki (https).';

  @override
  String get errUnsafeRedirect => 'Link przekierowuje na niebezpieczny adres.';

  @override
  String get errTooManyRedirects => 'Zbyt wiele przekierowań.';

  @override
  String get errNotPermitted => 'Pobranie tego materiału jest niedozwolone.';

  @override
  String get errContentUnavailable =>
      'Materiał jest niedostępny lub został usunięty.';

  @override
  String get errNetworkLost => 'Utracono połączenie.';

  @override
  String get errNoConnection => 'Brak połączenia z internetem.';

  @override
  String get errWifiRequired =>
      'Oczekiwanie na Wi-Fi (włączone pobieranie tylko przez Wi-Fi).';

  @override
  String get errTimeout => 'Serwer nie odpowiedział na czas.';

  @override
  String get errHttpError => 'Serwer zwrócił błąd.';

  @override
  String get errFileTooLarge => 'Plik jest za duży.';

  @override
  String get errInsufficientStorage => 'Za mało wolnego miejsca na urządzeniu.';

  @override
  String get errConversionFailed => 'Konwersja nie powiodła się.';

  @override
  String get errUnsupportedFormat =>
      'Ten format lub kodek nie jest obsługiwany dla tego pliku.';

  @override
  String get errStorageWriteFailed => 'Nie udało się zapisać pliku.';

  @override
  String get errCancelled => 'Anulowano.';

  @override
  String get errNoCredits => 'Brak kredytów pobierania.';

  @override
  String get errAdNotAvailable => 'Reklama niedostępna.';

  @override
  String get errUnknown => 'Coś poszło nie tak.';

  @override
  String get converterTitle => 'Konwerter lokalny';

  @override
  String get converterSubtitle => 'Działa offline. Bez reklam i kredytów.';

  @override
  String get converterPick => 'Wybierz pliki';

  @override
  String get converterAddMore => 'Dodaj pliki';

  @override
  String get converterEmpty =>
      'Wybierz pliki audio lub wideo z telefonu, aby je przekonwertować, skompresować, przyciąć lub wyodrębnić dźwięk.';

  @override
  String get converterOutput => 'Wynik';

  @override
  String get converterResolution => 'Rozdzielczość';

  @override
  String get converterCodec => 'Kodek wideo';

  @override
  String get converterCompression => 'Kompresja';

  @override
  String get compressionHigh => 'Wysoka jakość';

  @override
  String get compressionBalanced => 'Zrównoważona';

  @override
  String get compressionSmall => 'Najmniejszy plik';

  @override
  String get converterTrim => 'Przycinanie';

  @override
  String get trimStart => 'Początek';

  @override
  String get trimEnd => 'Koniec';

  @override
  String get trimHint => 'mm:ss';

  @override
  String get invalidTime => 'Nieprawidłowy zakres czasu';

  @override
  String get converterMetadata => 'Metadane';

  @override
  String get metaTitle => 'Tytuł';

  @override
  String get metaArtist => 'Wykonawca';

  @override
  String get metaAlbum => 'Album';

  @override
  String converterStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Konwertuj $count pliku',
      many: 'Konwertuj $count plików',
      few: 'Konwertuj $count pliki',
      one: 'Konwertuj plik',
    );
    return '$_temp0';
  }

  @override
  String converterQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rozpoczęto $count konwersji',
      many: 'Rozpoczęto $count konwersji',
      few: 'Rozpoczęto $count konwersje',
      one: 'Rozpoczęto konwersję',
    );
    return '$_temp0';
  }

  @override
  String get converterEngineUnavailable =>
      'Silnik konwersji nie jest dostępny na tej platformie.';

  @override
  String get converterNoAudio => 'Ten plik nie zawiera ścieżki dźwiękowej.';

  @override
  String get converterAnalyzing => 'Odczytywanie pliku…';

  @override
  String get converterBatchNote =>
      'Te same ustawienia zostaną zastosowane do wszystkich plików.';

  @override
  String get kindAudio => 'Audio';

  @override
  String get kindVideo => 'Wideo';

  @override
  String get kindImage => 'Obraz';

  @override
  String get kindOther => 'Inne';

  @override
  String get libraryTitle => 'Biblioteka';

  @override
  String get librarySearch => 'Szukaj plików';

  @override
  String get libraryEmpty => 'Brak plików.';

  @override
  String get sortNewest => 'Najnowsze';

  @override
  String get sortOldest => 'Najstarsze';

  @override
  String get sortName => 'Nazwa';

  @override
  String get sortSize => 'Rozmiar';

  @override
  String get filterAll => 'Wszystkie';

  @override
  String get filterPlatform => 'Źródło';

  @override
  String get filterFormat => 'Format';

  @override
  String get viewGrid => 'Widok siatki';

  @override
  String get viewList => 'Widok listy';

  @override
  String librarySelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zaznaczono $count',
      many: 'Zaznaczono $count',
      few: 'Zaznaczono $count',
      one: 'Zaznaczono 1',
    );
    return '$_temp0';
  }

  @override
  String libraryDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunąć $count pliku z urządzenia?',
      many: 'Usunąć $count plików z urządzenia?',
      few: 'Usunąć $count pliki z urządzenia?',
      one: 'Usunąć ten plik z urządzenia?',
    );
    return '$_temp0';
  }

  @override
  String get libraryRenameTitle => 'Zmień nazwę pliku';

  @override
  String get libraryInfo => 'Informacje o pliku';

  @override
  String get libraryRemoveFromList => 'Usuń z listy';

  @override
  String get infoName => 'Nazwa';

  @override
  String get infoType => 'Typ';

  @override
  String get infoSize => 'Rozmiar';

  @override
  String get infoDate => 'Data';

  @override
  String get infoSource => 'Źródło';

  @override
  String get infoDuration => 'Czas trwania';

  @override
  String get infoLocation => 'Lokalizacja';

  @override
  String get fileMissing => 'Plik nie istnieje już na urządzeniu.';

  @override
  String get actionFailed => 'Nie udało się wykonać operacji.';

  @override
  String get convertThis => 'Konwertuj';

  @override
  String get playerTitle => 'Odtwarzacz';

  @override
  String get playerError => 'Nie można odtworzyć tego pliku.';

  @override
  String get rewardsTitle => 'Nagrody';

  @override
  String get rewardsAvailable => 'Dostępne pobrania';

  @override
  String get rewardsBonus => 'Kredyty dodatkowe';

  @override
  String get rewardsFreeToday => 'Darmowe dzisiaj';

  @override
  String rewardsFreeTodayValue(int remaining, int perDay) {
    return '$remaining / $perDay';
  }

  @override
  String rewardsMax(int max) {
    return 'Maksymalna liczba kredytów: $max';
  }

  @override
  String get rewardsWatch => 'Obejrzyj reklamę: +1 kredyt';

  @override
  String get rewardsAtMax => 'Osiągnięto limit kredytów.';

  @override
  String get rewardsEarnedHistory => 'Zdobyte';

  @override
  String get rewardsUsedHistory => 'Wykorzystane i zwrócone';

  @override
  String get rewardsHistoryEmpty => 'Brak historii.';

  @override
  String get ledgerEarned => 'Zdobyty kredyt (reklama)';

  @override
  String get ledgerSpentFree => 'Wykorzystano darmowe pobranie';

  @override
  String get ledgerSpentBonus => 'Wykorzystano kredyt';

  @override
  String get ledgerRefunded =>
      'Zwrócono kredyt (pobieranie nieudane lub anulowane)';

  @override
  String get rewardsRulesTitle => 'Zasady nagród';

  @override
  String rewardsRules(int perDay, int perAd, int max, int perDownload) {
    return '• Codziennie otrzymujesz $perDay darmowe pobranie.\n• Dobrowolne obejrzenie reklamy daje $perAd dodatkowy kredyt, maksymalnie $max kredytów.\n• Jedno pobranie kosztuje $perDownload kredyt. Jeśli pobieranie się nie powiedzie lub zostanie anulowane, kredyt wraca.\n• Konwersja własnych plików lokalnych jest zawsze bezpłatna.\n• Nie musisz klikać reklam ani niczego instalować.\n• Kredyty są bezpłatne, nie mają wartości pieniężnej, nie można ich wymienić na pieniądze, przekazać innym osobom ani wykorzystać poza aplikacją.';
  }

  @override
  String get rewardsLocalNote =>
      'Kredyty są przechowywane wyłącznie na tym urządzeniu (bez konta i serwera). Odinstalowanie aplikacji lub wyczyszczenie jej danych usuwa je.';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get sectionAppearance => 'Wygląd';

  @override
  String get themeTitle => 'Motyw';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get themeSystem => 'Systemowy';

  @override
  String get language => 'Język';

  @override
  String get languageSystem => 'Język systemu';

  @override
  String get languagePolish => 'Polski';

  @override
  String get languageEnglish => 'English';

  @override
  String get sectionDefaults => 'Domyślne';

  @override
  String get defaultType => 'Domyślny typ';

  @override
  String get defaultAudioFormat => 'Domyślny format audio';

  @override
  String get defaultAudioQuality => 'Domyślna jakość audio';

  @override
  String get defaultVideoFormat => 'Domyślny format wideo';

  @override
  String get defaultVideoQuality => 'Domyślna jakość wideo';

  @override
  String get sectionStorage => 'Pamięć';

  @override
  String get saveLocation => 'Lokalizacja zapisu';

  @override
  String get saveLocationDefault =>
      'Muzyka / Filmy / Obrazy / Pobrane → MediaConvert';

  @override
  String get chooseFolder => 'Wybierz folder';

  @override
  String get resetFolder => 'Użyj domyślnych folderów';

  @override
  String get sectionNetwork => 'Pobieranie';

  @override
  String get wifiOnly => 'Pobieraj tylko przez Wi-Fi';

  @override
  String get wifiOnlySub => 'Pobieranie czeka, aż Wi-Fi będzie dostępne.';

  @override
  String get concurrent => 'Równoczesne pobrania';

  @override
  String get notifications => 'Powiadomienia';

  @override
  String get notificationsSub => 'Powiadomienia o postępie i zakończeniu';

  @override
  String get cache => 'Pamięć podręczna';

  @override
  String cacheSize(String size) {
    return 'Pliki tymczasowe: $size';
  }

  @override
  String get clearCache => 'Wyczyść pamięć podręczną';

  @override
  String get cacheCleared => 'Wyczyszczono pamięć podręczną';

  @override
  String get sectionPrivacy => 'Prywatność i informacje prawne';

  @override
  String get adPrivacy => 'Ustawienia prywatności reklam';

  @override
  String get adPrivacySub => 'Zmień zgodę na reklamy spersonalizowane';

  @override
  String get adPrivacyNotRequired =>
      'W Twoim regionie nie są wymagane ustawienia prywatności.';

  @override
  String get terms => 'Regulamin';

  @override
  String get privacyPolicy => 'Polityka prywatności';

  @override
  String get licenses => 'Licencje open source';

  @override
  String version(String version) {
    return 'Wersja $version';
  }

  @override
  String get adsTestMode => 'Tryb reklam testowych';

  @override
  String get adsMisconfigured =>
      'Reklamy wyłączone: nie skonfigurowano produkcyjnych identyfikatorów reklam.';

  @override
  String notifActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'MediaConvert: $count zadania w toku',
      many: 'MediaConvert: $count zadań w toku',
      few: 'MediaConvert: $count zadania w toku',
      one: 'MediaConvert: 1 zadanie w toku',
    );
    return '$_temp0';
  }

  @override
  String notifProgress(String title, int percent) {
    return '$title – $percent%';
  }

  @override
  String get notifCompleted => 'Plik zapisany';

  @override
  String get notifFailed => 'Zadanie nie powiodło się';
}
