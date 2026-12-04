# Spec: Dynamiczne kody QR mapowane do linków NFC

## ADDED Requirements

### Requirement: Stabilny krótki adres `/q/{code}`
Aplikacja SHALL udostępniać stabilny, path-based adres `origin + '/q/' + code`, który po wydrukowaniu kodu QR można rozwiązać na aktualny zasób docelowy bez zmiany samego adresu.

#### Scenario: Bezpośrednie wejście na krótki adres
- **WHEN** użytkownik otworzy `origin/q/{code}` w przeglądarce
- **THEN** Firebase Hosting serwuje `index.html` dzięki rewrite'owi SPA
- **AND** `frontend/src/index.js` rozpoznaje ścieżkę `/q/{code}` przed inicjalizacją widoku Elm
- **AND** aplikacja podejmuje próbę rozwiązania mapowania

#### Scenario: Odświeżenie i ponowne wejście
- **WHEN** użytkownik odświeży stronę `/q/{code}` lub otworzy ją z zakładki
- **THEN** adres nadal działa i prowadzi do aktualnego celu
- **AND** nie występuje błąd 404 ani potrzeba logowania do samego rozwiązania kodu

#### Scenario: Niepoprawny format kodu w adresie
- **WHEN** ścieżka `/q/` nie zawiera kodu albo kod nie pasuje do `^[2-9A-HJKMNP-TV-Z]{6,8}$` po normalizacji
- **THEN** aplikacja nie wykonuje przekierowania
- **AND** pokazuje ekran „Nie znaleziono kodu QR” z linkiem do strony głównej

#### Scenario: Zachowanie przycisku wstecz
- **WHEN** użytkownik zostanie przekierowany z `/q/{code}` do celu
- **THEN** adres celu jest ustawiany przez `history.replaceState`
- **AND** przycisk „wstecz” wraca do strony sprzed skanu, a nie do `/q/{code}`

---

### Requirement: Model mapowania `qrMappings/{code}`
System SHALL przechowywać mapowanie kodu QR w dokumencie `qrMappings/{code}` zawierającym właściciela, typ i identyfikator celu, ścieżkę docelową, flagę aktywności oraz znaczniki czasu.

#### Scenario: Utworzenie mapowania
- **WHEN** właściciel generuje kod QR dla zasobu
- **THEN** powstaje dokument `qrMappings/{code}` z polami `code`, `ownerUid`, `targetType`, `targetId`, `targetPath`, `active`, `createdAt`, `updatedAt`
- **AND** `code` jest identyczne z identyfikatorem dokumentu i znormalizowane do wielkich liter
- **AND** `createdAt` i `updatedAt` są ustawiane znacznikiem czasu serwera

#### Scenario: Dozwolone typy celu
- **WHEN** zapisywane jest mapowanie
- **THEN** `targetType` należy do zbioru `hive`, `ulik`, `breedingFrame`, `apiary`, `publicProfile`
- **AND** `targetPath` odpowiada kanonicznej ścieżce dla tego typu: `#hive/{apiaryId}/{hiveId}`, `#ulik/{apiaryId}/{ulikId}`, `#breeding-frame/{frameId}`, `#apiary/{apiaryId}` lub `/{slug}`
- **AND** zapis z innym typem lub ścieżką jest odrzucany

#### Scenario: Brak danych osobowych w mapowaniu
- **WHEN** odczytywane jest publiczne mapowanie
- **THEN** dokument zawiera wyłącznie kod, właściciela, typ celu, identyfikator celu, ścieżkę, aktywność i znaczniki czasu
- **AND** nie zawiera nazw zasobów, adresów, telefonów, adresów e-mail ani innych danych osobowych

#### Scenario: Publiczny profil jako cel
- **WHEN** `targetType == 'publicProfile'`
- **THEN** `targetId` zawiera `slug` publicznego profilu, a nie `uid` właściciela
- **AND** `targetPath` ma postać `/{slug}`
- **AND** mapowanie nie ujawnia identyfikatora użytkownika

#### Scenario: Wiele mapowań dla jednego zasobu
- **WHEN** właściciel wygeneruje kilka kodów dla tego samego zasobu
- **THEN** każde mapowanie istnieje jako osobny dokument z własnym kodem
- **AND** zmiana celu jednego mapowania nie zmienia pozostałych

---

### Requirement: Generowanie nieodgadywalnego kodu i obsługa kolizji
Aplikacja SHALL generować kody 6–8 znaków w alfabecie base32/URL-safe przy użyciu kryptograficznego źródła losowości oraz SHALL wykrywać i rozwiązywać kolizje.

#### Scenario: Wygenerowanie kodu
- **WHEN** właściciel wybierze „Wygeneruj kod QR”
- **THEN** aplikacja losuje domyślnie 7 znaków z alfabetu `23456789ABCDEFGHJKMNPQRSTVWXYZ`
- **AND** używa `crypto.getRandomValues`, a nie `Math.random`
- **AND** kod jest zgodny z `^[2-9A-HJKMNP-TV-Z]{6,8}$`

#### Scenario: Kolizja kodu
- **WHEN** próba utworzenia dokumentu `qrMappings/{code}` nie powiedzie się, ponieważ kod już istnieje
- **THEN** aplikacja traktuje to jako kolizję i losuje nowy kod
- **AND** ponawia maksymalnie 5 razy
- **AND** po wyczerpaniu prób pokazuje błąd bez tworzenia częściowego mapowania

#### Scenario: Normalizacja kodu w adresie
- **WHEN** użytkownik otworzy `/q/abc2345` małymi literami
- **THEN** aplikacja normalizuje kod do wielkich liter przed odczytem
- **AND** prawidłowy kod nadal prowadzi do celu

#### Scenario: Niezmienność kodu
- **WHEN** mapowanie jest aktualizowane, dezaktywowane lub reaktywowane
- **THEN** pole `code` pozostaje niezmienione
- **AND** wcześniej wydrukowany kod QR nadal działa

---

### Requirement: Publiczny odczyt i rozwiązywanie mapowania
Aplikacja SHALL publicznie odczytywać wyłącznie aktywne mapowanie po nieprzezroczystym kodzie i SHALL przekierowywać do jego `targetPath` bez omijania reguł dostępu do zasobu docelowego.

#### Scenario: Rozwiązanie aktywnego mapowania
- **WHEN** użytkownik otworzy `/q/{code}` dla aktywnego mapowania
- **THEN** aplikacja odczytuje dokument `qrMappings/{code}` przez publiczny `get`
- **AND** ustawia adres na `targetPath` przez `history.replaceState`
- **AND** dla `targetPath` zaczynającego się od `#` używa ścieżki absolutnej `'/' + targetPath`, aby nie powstał adres `/q/{code}#...`
- **AND** uruchamia nawigację Elm odpowiednią dla typu celu (`#...` lub ścieżka publiczna)

#### Scenario: Cel prywatny bez uprawnień
- **WHEN** mapowanie wskazuje ul, ulik, ramkę hodowlaną lub pasieczysko, a użytkownik nie jest właścicielem i nie jest zalogowany
- **THEN** aplikacja nawiguje do docelowego widoku, ale reguły Firestore nie zwracają danych zasobu
- **AND** widok pokazuje „brak dostępu” lub prosi o logowanie
- **AND** samo mapowanie nie przyznaje dostępu do zasobu

#### Scenario: Cel prywatny po zalogowaniu bez uprawnień
- **WHEN** zalogowany użytkownik niebędący właścicielem otworzy kod wskazujący prywatny zasób
- **THEN** aplikacja pokazuje „brak dostępu”
- **AND** nie ujawnia nazwy, notatek ani innych danych zasobu

#### Scenario: Publiczny profil jako cel
- **WHEN** mapowanie wskazuje opublikowany publiczny profil pasieki
- **THEN** aplikacja otwiera `/{slug}` bez wymagania logowania
- **AND** profil renderuje wyłącznie dane publiczne

#### Scenario: Nieaktywne mapowanie
- **WHEN** dokument istnieje, ale `active == false`
- **THEN** publiczny odczyt jest odmawiany przez reguły Firestore
- **AND** aplikacja pokazuje „Kod QR jest nieaktywny” bez ujawniania celu
- **AND** nie następuje przekierowanie, nawet jeśli użytkownik jest właścicielem mapowania

#### Scenario: Nieznany kod
- **WHEN** dokument `qrMappings/{code}` nie istnieje
- **THEN** aplikacja pokazuje „Nie znaleziono kodu QR”
- **AND** nie wykonuje przekierowania ani nie ujawnia, czy podobny kod istnieje

---

### Requirement: Zmiana celu bez ponownego drukowania kodu QR
Właściciel SHALL móc zmienić zasób docelowy istniejącego mapowania bez zmiany kodu QR i bez ponownego drukowania etykiety.

#### Scenario: Przypisanie nowego celu
- **WHEN** właściciel wybierze „Zmień cel” i wskaże inny należący do niego zasób
- **THEN** aplikacja aktualizuje `targetType`, `targetId`, `targetPath` i `updatedAt`
- **AND** `code`, `ownerUid` i `createdAt` pozostają niezmienione
- **AND** ten sam kod QR prowadzi od tej chwili do nowego celu

#### Scenario: Zmiana celu na publiczny profil
- **WHEN** właściciel zmieni cel mapowania na swój opublikowany publiczny profil
- **THEN** `targetType` przyjmuje `publicProfile`, `targetId` przyjmuje `slug`, a `targetPath` przyjmuje `/{slug}`
- **AND** kod QR nadal działa bez zmiany

#### Scenario: Zmiana celu na zasób usunięty lub obcy
- **WHEN** właściciel próbuje wskazać zasób, który nie istnieje lub nie należy do niego
- **THEN** aplikacja blokuje zapis i pokazuje błąd
- **AND** dotychczasowy cel mapowania pozostaje bez zmian

#### Scenario: Dezaktywacja i reaktywacja
- **WHEN** właściciel dezaktywuje mapowanie
- **THEN** `active` zmienia się na `false`, a kod przestaje się rozwiązywać publicznie
- **AND** właściciel nadal widzi mapowanie w ustawieniach
- **AND** reaktywacja przywraca działanie tego samego kodu bez jego zmiany

---

### Requirement: Sekcja „Kod QR” w ustawieniach zasobu
Ustawienia zasobu SHALL udostępniać sekcję „Kod QR” z generowaniem, podglądem, kopiowaniem, pobieraniem, zmianą celu i dezaktywacją mapowania.

#### Scenario: Wygenerowanie i podgląd kodu
- **WHEN** właściciel otworzy ustawienia zasobu bez mapowania i wybierze „Wygeneruj kod QR”
- **THEN** aplikacja tworzy mapowanie i pokazuje podgląd kodu QR
- **AND** wyświetla pełny adres `origin + '/q/' + code`
- **AND** pokazuje stan „Aktywny”

#### Scenario: Kopiowanie krótkiego linku
- **WHEN** właściciel wybierze „Kopiuj link”
- **THEN** schowek otrzymuje dokładnie `origin + '/q/' + code`
- **AND** pojawia się potwierdzenie skopiowania

#### Scenario: Pobieranie PNG i SVG
- **WHEN** właściciel wybierze „Pobierz PNG” lub „Pobierz SVG”
- **THEN** przeglądarka pobiera plik `qr-{code}.png` lub `qr-{code}.svg`
- **AND** kod jest generowany lokalnie przez wspólne narzędzie QR, bez zewnętrznego serwisu
- **AND** PNG ma co najmniej 512×512 px i zachowany margines wokół kodu

#### Scenario: Ponowne otwarcie ustawień zasobu
- **WHEN** właściciel wróci do ustawień zasobu z istniejącym mapowaniem
- **THEN** widzi kod, adres, stan aktywności i akcje zmiany celu/dezaktywacji
- **AND** nie musi generować nowego kodu, aby zobaczyć istniejący

#### Scenario: Zasób bez właściciela lub bez uprawnień
- **WHEN** użytkownik niebędący właścicielem otworzy ustawienia zasobu
- **THEN** sekcja „Kod QR” jest ukryta lub nieaktywna
- **AND** reguły Firestore odmawiają jakiegokolwiek zapisu mapowania

#### Scenario: Brak wspólnego narzędzia QR
- **WHEN** zmiana `apiary-offer-and-promo-materials` nie jest jeszcze wdrożona
- **THEN** niniejsza zmiana dostarcza wspólny moduł/port generowania QR
- **AND** nie duplikuje implementacji w widokach

---

### Requirement: Bezpieczeństwo i reguły dostępu do mapowań
System SHALL zezwalać wyłącznie właścicielowi na tworzenie, aktualizację i usuwanie mapowań oraz SHALL udostępniać publicznie wyłącznie aktywne mapowania w trybie pojedynczego odczytu.

#### Scenario: Tworzenie mapowania przez właściciela
- **WHEN** zalogowany użytkownik tworzy dokument `qrMappings/{code}` z `ownerUid` równym własnemu uid
- **THEN** reguły Firestore zezwalają na utworzenie
- **AND** utworzenie z innym `ownerUid` jest odrzucane

#### Scenario: Aktualizacja mapowania przez właściciela
- **WHEN** właściciel aktualizuje mapowanie
- **THEN** reguły wymagają, aby `request.auth.uid == resource.data.ownerUid`
- **AND** wymagają, aby `request.resource.data.ownerUid == resource.data.ownerUid`
- **AND** wymagają, aby `request.resource.data.code == resource.data.code`

#### Scenario: Publiczny odczyt aktywnego mapowania
- **WHEN** niezalogowany użytkownik wykonuje `get` dokumentu z `active == true`
- **THEN** reguły zezwalają na odczyt
- **AND** nie zezwalają na `list` całej kolekcji

#### Scenario: Publiczny odczyt nieaktywnego mapowania
- **WHEN** niezalogowany użytkownik próbuje odczytać dokument z `active == false`
- **THEN** reguły odmawiają dostępu
- **AND** aplikacja pokazuje komunikat o nieaktywnym kodzie

#### Scenario: Lista mapowań właściciela
- **WHEN** zalogowany właściciel odpytuje kolekcję z filtrem `ownerUid == uid`
- **THEN** reguły zezwalają na odczyt jego mapowań, w tym nieaktywnych
- **AND** nie ujawniają mapowań innych użytkowników

#### Scenario: Brak open redirect
- **WHEN** zapisywany lub rozwiązywany jest `targetPath`
- **THEN** aplikacja akceptuje wyłącznie ścieżki wewnętrzne z dozwolonej listy
- **AND** odrzuca adresy z inną domeną, schematem `javascript:` lub dowolnym nieznanym prefiksem
- **AND** kod QR nie może przekierować użytkownika poza aplikację

#### Scenario: Brak danych osobowych i rate limitingu
- **WHEN** publiczny użytkownik odczytuje mapowanie
- **THEN** odpowiedź nie zawiera danych osobowych
- **AND** aplikacja nie implementuje klienckiego rate limitingu — jest to świadome ograniczenie MVP
- **AND** ochrona opiera się na nieodgadywalności kodów i regułach Firestore

---

### Requirement: Obsługa błędów i przypadków brzegowych
Aplikacja SHALL obsługiwać nieznane, nieaktywne i usunięte cele oraz błędy sieci bez pozostawiania użytkownika na pustym ekranie.

#### Scenario: Usunięty zasób docelowy
- **WHEN** mapowanie wskazuje zasób, który został usunięty
- **THEN** aplikacja pokazuje „Nie znaleziono zasobu”
- **AND** właściciel widzi w ustawieniach sugestię zmiany celu
- **AND** kod QR pozostaje niezmieniony

#### Scenario: Błąd sieci lub offline
- **WHEN** próba odczytu mapowania nie powiedzie się z powodu braku sieci
- **THEN** aplikacja pokazuje komunikat o braku połączenia i akcję „Spróbuj ponownie”
- **AND** adres `/q/{code}` pozostaje w pasku adresu
- **AND** nie następuje częściowe przekierowanie ani utrata kodu

#### Scenario: Błąd uprawnień podczas zapisu
- **WHEN** zapis mapowania zostanie odrzucony przez reguły Firestore
- **THEN** aplikacja pokazuje czytelny komunikat
- **AND** nie pozostawia częściowo utworzonego mapowania w UI
- **AND** dotychczasowe mapowania pozostają bez zmian

#### Scenario: Kod prowadzący do zasobu bez dostępu
- **WHEN** użytkownik bez uprawnień rozwiąże kod wskazujący prywatny zasób
- **THEN** aplikacja pokazuje „brak dostępu”
- **AND** nie ujawnia, jaki zasób kryje się za kodem

---

### Requirement: Spójność interfejsu, i18n i trybu ciemnego
Sekcja „Kod QR” SHALL być spójna wizualnie z aplikacją, responsywna, przetłumaczona PL/EN i czytelna w trybie jasnym oraz ciemnym (`dark:`).

#### Scenario: Widoczność w trybie jasnym i ciemnym
- **WHEN** użytkownik przegląda sekcję „Kod QR” w trybie jasnym lub ciemnym
- **THEN** podgląd kodu, adres, przyciski i komunikaty mają wystarczający kontrast
- **AND** stylizacja jest spójna z pozostałymi ustawieniami zasobu

#### Scenario: Przełączenie języka
- **WHEN** użytkownik zmieni język aplikacji na polski lub angielski
- **THEN** wszystkie etykiety, komunikaty i akcje sekcji „Kod QR” są wyświetlane w wybranym języku
- **AND** nie pojawiają się nieprzetłumaczone teksty

#### Scenario: Układ mobilny
- **WHEN** użytkownik otworzy sekcję „Kod QR” na wąskim ekranie
- **THEN** podgląd kodu i przyciski zawijają się bez poziomego przewijania
- **AND** wszystkie akcje pozostają dostępne dotykowo

---

### Requirement: Testy dynamicznych kodów QR
Zmiana SHALL być pokryta testami jednostkowymi, testami reguł Firestore i testami E2E obejmującymi generowanie, zmianę celu, dezaktywację i rozwiązywanie.

#### Scenario: Testy jednostkowe kodu i ścieżek
- **WHEN** uruchomione zostaną testy Elm
- **THEN** testy obejmują walidację formatu kodu, normalizację wielkości liter, dozwolone pary `targetType`/`targetPath`, budowę adresu QR i odrzucanie ścieżek zewnętrznych

#### Scenario: Testy reguł Firestore
- **WHEN** uruchomione zostaną testy reguł
- **THEN** obejmują publiczny `get` aktywnego mapowania, odmowę dla nieaktywnego, odmowę `list` bez logowania, zapis tylko właściciela oraz niezmienność `code` i `ownerUid`

#### Scenario: Test E2E generowania i skanowania
- **WHEN** uruchomiony zostanie scenariusz E2E
- **THEN** obejmuje wygenerowanie kodu, skopiowanie linku, pobranie PNG/SVG oraz bezpośrednie wejście na `/q/{code}` i przejście do celu

#### Scenario: Test E2E zmiany celu
- **WHEN** uruchomiony zostanie scenariusz E2E zmiany celu
- **THEN** ten sam kod po zmianie celu prowadzi do nowego zasobu
- **AND** adres `/q/{code}` i kod QR pozostają niezmienione

#### Scenario: Test E2E błędów
- **WHEN** uruchomiony zostanie scenariusz E2E błędów
- **THEN** obejmuje nieznany kod, nieaktywne mapowanie, brak dostępu do prywatnego celu oraz symulowany brak sieci
- **AND** każdy przypadek pokazuje czytelny komunikat bez pustego ekranu
