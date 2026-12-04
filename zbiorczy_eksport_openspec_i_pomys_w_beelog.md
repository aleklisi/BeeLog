# Zbiorczy eksport pomysłów, skilli i specyfikacji OpenSpec (BeeLog)

> **Instrukcja dla lokalnego agenta AI:**
> Poniższy dokument zawiera kompletną listę zmian i specyfikacji OpenSpec dla projektu **BeeLog** (Elm MVU + Vite + Firebase / Cloud Firestore + Tailwind CSS, tryb jasny i ciemny `dark:`, walidacja `make test_openspec`, testy `make elm_test` oraz `make e2e_test`).
> Dla każdej sekcji `## CHANGE: <change-id>`:
> 1. Utwórz katalog `openspec/changes/<change-id>/`.
> 2. Zapisz treść z podsekcji `### proposal.md` do `openspec/changes/<change-id>/proposal.md`.
> 3. Zapisz treść z podsekcji `### specs/<spec-id>/spec.md` do `openspec/changes/<change-id>/specs/<spec-id>/spec.md`.
> 4. Opcjonalnie zapisz podsekcję `### notes_and_questions.md` jako notatkę roboczą przy implementacji.
> 5. Po wygenerowaniu plików uruchom `make test_openspec`, aby zweryfikować poprawność formatu OpenSpec.

---

## CHANGE: `queen-rearing-csv-export`

### `proposal.md`
```markdown
# Change: Eksport danych do CSV o hodowli matek pszczelich

## Why
Pszczelarze korzystający z modułu hodowli matek pszczelich w aplikacji BeeLog potrzebują możliwości wyeksportowania zebranych danych hodowlanych do pliku CSV w celu dalszej analizy, archiwizacji lub pracy w arkuszach kalkulacyjnych poza aplikacją.

## What Changes
- Dodanie akcji eksportu danych o hodowli matek pszczelich do formatu CSV w obszarze hodowli matek.
- Przygotowanie eksportu danych obejmującego serie matek oraz powiązane zasoby hodowlane (matki reproduktorki, startery, finishery — o ile są dostępne w stanie/danych modułu).
- Zapewnienie poprawnego kodowania i formatowania pliku CSV (m.in. obsługa znaków polskich, separatorów oraz escapowania pól zawierających przecinki, cudzysłów lub nowe linie).
- Zachowanie spójności z architekturą BeeLog (Elm MVU, Cloud Firestore, tryb jasny i ciemny `dark:`, testy `make test_openspec`, `make elm_test`, `make e2e_test`).

## Impact
- Affected specs: `queen-rearing-csv-export`
- Affected code: moduł hodowli matek w Elm (generowanie i pobieranie pliku CSV, przyciski/akcje w widoku hodowli matek, testy jednostkowe i E2E oraz walidacja OpenSpec).
```

### `specs/queen-rearing-csv-export/spec.md`
```markdown
# Spec: Eksport danych do CSV o hodowli matek pszczelich

## ADDED Requirements

### Requirement: Eksport danych hodowli matek do pliku CSV
Moduł **Hodowli matek** MUSI umożliwiać użytkownikowi wyeksportowanie danych dotyczących hodowli matek pszczelich do pliku w formacie **CSV**.

#### Scenario: Pomyślny eksport danych do CSV
- **WHEN** użytkownik w widoku **Hodowli matek** uruchomi akcję eksportu do CSV i istnieją dane do wyeksportowania
- **THEN** aplikacja generuje i uruchamia pobranie pliku CSV zawierającego dane hodowlane

#### Scenario: Brak danych lub obsługa pustego zbioru
- **WHEN** użytkownik uruchomi eksport do CSV, gdy brak danych do wyeksportowania (np. brak serii matek)
- **THEN** aplikacja informuje użytkownika w czytelny sposób lub generuje plik wyłącznie z nagłówkiem bez błędów działania

---

### Requirement: Poprawne formatowanie i bezpieczeństwo danych w CSV
Wygenerowany plik CSV MUSI być poprawnie sformatowany, odporny na znaki specjalne w polach tekstowych oraz zgodny ze znakami narodowymi (UTF-8).

#### Scenario: Pola zawierające przecinki, znaki nowej linii lub polskie znaki
- **WHEN** rekord eksportowany do CSV zawiera polskie znaki diakrytyczne, przecinki, cudzysłów lub znak nowej linii
- **THEN** wartości są poprawnie zabezpieczone (escapowane) i kodowane tak, aby poprawnie otwierały się w popularnych arkuszach kalkulacyjnych

---

### Requirement: Spójność interfejsu i trybów jasnego oraz ciemnego (`dark:`)
Elementy interfejsu związane z eksportem do CSV MUSZĄ być spójne wizualnie z aplikacją **BeeLog** w trybie jasnym oraz ciemnym (`dark:`).

#### Scenario: Widoczność i czytelność akcji eksportu w trybie jasnym i ciemnym
- **WHEN** użytkownik przegląda widok **Hodowli matek** w trybie jasnym lub ciemnym (`dark:`)
- **THEN** akcja eksportu do CSV jest wyraźnie widoczna, dostępna dotykowo i czytelna w obu motywach
```

### `notes_and_questions.md`
- **Do sprawdzenia przez AI w kodzie:** struktura danych hodowli matek w Elm/Firestore, mechanizm pobierania plików w Elm/Vite, miejsce i styl przycisku eksportu (`dark:`).
- **Do decyzji przy implementacji:** zakres eksportowanych danych (serie vs serie + reproduktorki/startery/finishery), separator (`;` vs `,`), obecność UTF-8 BOM, format nazwy pliku i miejsce wywołania (widok główny, widok serii, oba).

---

## CHANGE: `apiary-sharing-between-users`

### `proposal.md`
```markdown
# Change: Udostępnianie pasieczysk między użytkownikami

## Why
Pszczelarze współpracujący przy prowadzeniu pasieki (np. rodzina, pomocnicy lub wspólnicy) potrzebują możliwości udostępniania wybranych pasieczysk innym użytkownikom w aplikacji BeeLog, tak aby każda upoważniona osoba mogła pracować na tych samych danych bez dzielenia jednego konta Google.

## What Changes
- Dodanie sekcji **Udostępnij** w ustawieniach konkretnego pasieczyska.
- Umożliwienie dodawania oraz usuwania adresów e-mail osób, którym dane pasieczysko jest udostępniane.
- Zapewnienie dostępu do udostępnionego pasieczyska użytkownikom powiązanym z dodanymi adresami e-mail (w warstwie aplikacji Elm oraz reguł bezpieczeństwa Firestore).
- Zachowanie spójności z architekturą BeeLog (Elm MVU, Cloud Firestore, tryb jasny i ciemny `dark:`, testy `make test_openspec`, `make elm_test`, `make e2e_test`).

## Impact
- Affected specs: `apiary-sharing`
- Affected code: ustawienia pasieczyska i model pasieczyska w Elm, zapytania i reguły bezpieczeństwa `firestore.rules`, tryb jasny i ciemny `dark:`, testy `make test_openspec`, `make elm_test`, `make e2e_test`.
```

### `specs/apiary-sharing/spec.md`
```markdown
# Spec: Udostępnianie pasieczysk między użytkownikami

## ADDED Requirements

### Requirement: Sekcja Udostępnij w ustawieniach pasieczyska
Ustawienia konkretnego pasieczyska MUSZĄ zawierać sekcję **Udostępnij**, w której właściciel może dodawać adresy e-mail użytkowników, którym udostępnia to pasieczysko.

#### Scenario: Dodanie adresu e-mail w sekcji Udostępnij
- **WHEN** użytkownik otwiera ustawienia pasieczyska, przechodzi do sekcji **Udostępnij**, podaje adres e-mail innego użytkownika i zatwierdza dodanie
- **THEN** podany adres e-mail zostaje przypisany do listy osób mających dostęp do tego pasieczyska i zapisany

#### Scenario: Usunięcie lub modyfikacja udostępnienia
- **WHEN** użytkownik usunie adres e-mail z sekcji **Udostępnij** w ustawieniach pasieczyska
- **THEN** dany adres e-mail przestaje znajdować się na liście udostępnienia tego pasieczyska

---

### Requirement: Dostęp do udostępnionego pasieczyska dla wskazanych użytkowników
Pasieczysko udostępnione poprzez podanie adresu e-mail MUSI być dostępne dla użytkownika powiązanego z tym adresem e-mail zgodnie z zakresem udostępnienia.

#### Scenario: Użytkownik widzi udostępnione mu pasieczysko
- **WHEN** użytkownik, którego adres e-mail został dodany w sekcji **Udostępnij** pasieczyska, zaloguje się do aplikacji BeeLog
- **THEN** ma dostęp do udostępnionego pasieczyska
```

### `notes_and_questions.md`
- **Do sprawdzenia przez AI w kodzie:** struktura dokumentu pasieczyska i ścieżek w Firestore, obecne reguły `firestore.rules`, sposób pobierania pasieczysk użytkownika w Elm.
- **Do decyzji przy implementacji:** poziom uprawnień współdzielonego użytkownika (pełna edycja uli/notatek vs tylko odczyt, czy może usuwać pasieczysko/zmieniać listę udostępnień), normalizacja/walidacja e-maili (małe litery, duplikaty) oraz obsługa przypadku, gdy zaproszony e-mail nie logował się jeszcze do BeeLoga.

---

## CHANGE: `collapsible-hive-settings`

### `proposal.md`
```markdown
# Change: Zwijane sekcje ustawień ula w widoku ula

## Why
Widok pojedynczego ula w aplikacji BeeLog zawiera ustawienia i parametry konfiguracyjne ula (takie jak typ ula, link/tag NFC i inne dane techniczne), które zajmują miejsce nad bieżącą pracą z ulem i notatkami. Zastosowanie zwijanych sekcji — analogicznie do mechanizmu w panelu Ustawień (`/`) — poprawia czytelność ekranu podczas pracy w terenie.

## What Changes
- Przekształcenie sekcji ustawień w widoku ula (m.in. typ ula, link/tag NFC i pozostałe parametry konfiguracyjne ula) w sekcje zwijane/rozwijane.
- Zachowanie spójnego wzorca interakcji i wyglądu ze zwijanymi sekcjami w panelu Ustawień (`/`).
- Zachowanie spójności z architekturą BeeLog (Elm MVU, Cloud Firestore, tryb jasny i ciemny `dark:`, testy `make test_openspec`, `make elm_test`, `make e2e_test`).

## Impact
- Affected specs: `collapsible-hive-settings`
- Affected code: widok szczegółów ula i stan UI w Elm, style Tailwind CSS (`dark:`), testy `make test_openspec`, `make elm_test`, `make e2e_test`.
```

### `specs/collapsible-hive-settings/spec.md`
```markdown
# Spec: Zwijane sekcje ustawień ula w widoku ula

## ADDED Requirements

### Requirement: Zwijanie i rozwijanie sekcji ustawień w widoku ula
W widoku pojedynczego ula sekcje ustawień ula (takie jak typ ula, link/tag NFC oraz inne parametry konfiguracyjne ula) MUSZĄ mieć możliwość zwijania i rozwijania, analogicznie do zwijanych sekcji w panelu Ustawień (`/`).

#### Scenario: Zwinięcie i rozwinięcie sekcji ustawień ula
- **WHEN** użytkownik otwiera widok ula i klika nagłówek lub przełącznik sekcji ustawień ula (np. typ ula, link NFC)
- **THEN** sekcja przełącza się pomiędzy stanem zwiniętym a rozwiniętym, ukrywając lub pokazując swoje pola bez utraty danych ula

---

### Requirement: Spójność wizualna i obsługa trybu ciemnego (`dark:`)
Zwijane sekcje ustawień w widoku ula MUSZĄ być wizualnie spójne z sekcjami w panelu Ustawień (`/`) i czytelne w trybie jasnym oraz ciemnym (`dark:`).

#### Scenario: Wyświetlanie zwijanych sekcji w trybie jasnym i ciemnym
- **WHEN** użytkownik korzysta z widoku ula w trybie jasnym lub ciemnym (`dark:`)
- **THEN** nagłówki sekcji, wskaźniki stanu zwinięcia/rozwinięcia oraz zawartość po rozwinięciu są wyraźnie czytelne i wygodne w obsłudze dotykowej
```

### `notes_and_questions.md`
- **Do sprawdzenia przez AI w kodzie:** implementacja zwijania w panelu Ustawień (`/`), obecny układ pól w widoku ula (typ ula, link NFC, matka, notatki).
- **Do decyzji przy implementacji:** domyślny stan sekcji po wejściu do widoku ula (zwinięte vs rozwinięte) oraz grupowanie sekcji (jedna wspólna sekcja „Ustawienia ula” czy osobne sekcje dla typu ula, NFC itd.).

---

## CHANGE: `queen-line-daily-availability`

### `proposal.md`
```markdown
# Change: Dostępność matek poszczególnych linii do sprzedaży w konkretnych dniach

## Why
Hodowcy matek pszczelich w aplikacji BeeLog potrzebują szybkiego wglądu w to, ile matek z poszczególnych linii hodowlanych będzie dostępnych w konkretnych dniach sezonu, aby lepiej planować sprzedaż, wysyłki lub odbiór przez klientów bez ręcznego przeliczania terminów w notatkach.

## What Changes
- Dodanie widoku lub sekcji prognozy/zestawienia dostępności matek poszczególnych linii w konkretnych dniach.
- Powiązanie wyliczania dostępności z istniejącym modelem serii matek, linii hodowlanych oraz statusów i terminów z trutowisk / ulików weselnych (`(B)`, `(M)`, `(N)`, `(UNC)`, terminy wygryzienia i unasiennienia).
- Umożliwienie filtrowania i przeglądania dostępności według linii hodowlanej oraz wybranego dnia lub zakresu dat.
- Zachowanie spójności z ekosystemem BeeLog (Elm MVU, Cloud Firestore, tryb jasny i ciemny `dark:`, testy `make test_openspec`, `make elm_test`, `make e2e_test`).

## Impact
- Affected specs: `queen-line-daily-availability`
- Affected code: moduł hodowli matek i trutowisk/ulików weselnych w Elm (logika wyliczania dostępności w dniach, widoki/filtry, tryb jasny i ciemny `dark:`, testy `make test_openspec`, `make elm_test`, `make e2e_test`).
```

### `specs/queen-line-daily-availability/spec.md`
```markdown
# Spec: Dostępność matek poszczególnych linii w konkretnych dniach

## ADDED Requirements

### Requirement: Zestawienie dostępności matek linii w konkretnych dniach
Moduł hodowli matek MUSI umożliwiać podgląd dostępności matek z poszczególnych linii hodowlanych w konkretnych dniach.

#### Scenario: Podgląd dostępności matek dla wybranego dnia i linii
- **WHEN** użytkownik otworzy zestawienie dostępności matek i wybierze dzień lub linię hodowlaną
- **THEN** aplikacja prezentuje liczbę lub status matek danej linii przypadających na wskazany dzień na podstawie danych serii i cyklu wychowu

#### Scenario: Brak dostępnych matek w wybranym dniu
- **WHEN** w wybranym dniu dla danej linii hodowlanej brak przewidywanych lub gotowych matek
- **THEN** widok czytelnie informuje o braku dostępności bez błędów działania

---

### Requirement: Spójność z danymi serii, linii i ulików weselnych oraz trybami `dark:`
Wyliczanie oraz prezentacja dostępności matek MUSZĄ uwzględniać dane serii/linii oraz stan i terminy ulików weselnych, a interfejs MUSI działać spójnie w trybie jasnym i ciemnym (`dark:`).

#### Scenario: Aktualizacja dostępności przy zmianie danych wychowu
- **WHEN** zaktualizowane zostaną dane serii matek lub stan ulika weselnego (np. `(M)`, `(N)`, `(UNC)` oraz spodziewane terminy)
- **THEN** zestawienie dostępności w konkretnych dniach odzwierciedla aktualny stan danych w trybie jasnym i ciemnym (`dark:`)
```

---

## CHANGE: `apiary-and-series-performance`

### `proposal.md`
```markdown
# Change: Analiza wydajności pasieczysk i serii hodowlanych

## Why
Pszczelarze prowadzący wiele pasieczysk oraz serii hodowlanych w aplikacji BeeLog potrzebują zbiorczego podglądu wydajności i skuteczności, aby porównywać lokalizacje oraz serie między sobą i podejmować lepsze decyzje hodowlane i gospodarcze.

## What Changes
- Dodanie widoku lub sekcji prezentującej wskaźniki i podsumowania wydajności dla pasieczysk oraz dla serii hodowlanych.
- Wyliczanie czytelnych metryk na podstawie istniejących danych w aplikacji (np. liczba uli/stanów ulików weselnych, terminy/wyniki serii, notatki/przeglądy) z obsługą przypadków z małą liczbą lub brakiem danych.
- Integracja z eksportem danych do CSV (gdzie to zasadne) oraz zachowanie spójności z ekosystemem BeeLog (Elm MVU, Cloud Firestore, tryb jasny i ciemny `dark:`, testy `make test_openspec`, `make elm_test`, `make e2e_test`).

## Impact
- Affected specs: `apiary-and-series-performance`
- Affected code: widoki i logika agregacji danych dla pasieczysk oraz serii hodowlanych w Elm, tryb jasny i ciemny `dark:`, testy `make test_openspec`, `make elm_test`, `make e2e_test`.
```

### `specs/apiary-and-series-performance/spec.md`
```markdown
# Spec: Analiza wydajności pasieczysk i serii hodowlanych

## ADDED Requirements

### Requirement: Podsumowanie wydajności pasieczysk
Aplikacja MUSI umożliwiać przegląd porównawczy lub podsumowanie wydajności poszczególnych pasieczysk na podstawie zgromadzonych danych.

#### Scenario: Porównanie pasieczysk przy dostępnych danych
- **WHEN** użytkownik otworzy podsumowanie wydajności pasieczysk, gdy w pasieczyskach istnieją dane
- **THEN** aplikacja prezentuje czytelne metryki/wskaźniki dla poszczególnych pasieczysk w trybie jasnym i ciemnym (`dark:`)

#### Scenario: Pasieczysko bez wystarczających danych
- **WHEN** pasieczysko nie posiada jeszcze danych do wyliczenia wskaźnika
- **THEN** widok bezpiecznie wyświetla wartość zerową lub informację o braku danych bez błędów

---

### Requirement: Podsumowanie wydajności serii hodowlanych
Moduł hodowli matek MUSI umożliwiać przegląd wydajności poszczególnych serii hodowlanych (np. skuteczności/przebiegu serii na podstawie zapisanych danych).

#### Scenario: Podgląd wydajności serii hodowlanych
- **WHEN** użytkownik przegląda zestawienie serii hodowlanych
- **THEN** aplikacja prezentuje kluczowe wskaźniki wydajności serii w sposób czytelny w trybie jasnym i ciemnym (`dark:`)
```

---

## CHANGE: `apiary-offer-and-promo-materials`

### `proposal.md`
```markdown
# Change: Wsparcie oferty pasieki i materiałów promocyjnych z QR/NFC

## Why
Pszczelarze promujący swoją pasiekę i ofertę (np. dostępne miody, matki pszczele, kontakt) potrzebują wygodnego sposobu prezentacji oferty oraz przygotowania prostych materiałów promocyjnych (etykiet, kodów QR prowadzących do strony pasieki `/nazwa_pasieki`) bez konieczności budowania rozbudowanego zewnętrznego sklepu.

## What Changes
- Rozszerzenie strony pasieki (`/nazwa_pasieki`) oraz powiązanych ustawień o przejrzystą prezentację oferty pasieki (np. dostępnych miodów, informacji kontaktowych, notatki w Markdown i zdjęcia pasieki).
- Umożliwienie łatwego przygotowania/pobrania kodu QR prowadzącego do strony pasieki lub powiązanego mapowania QR/NFC z myślą o wydruku na etykietach lub materiałach informacyjnych.
- Zachowanie spójności z ekosystemem BeeLog (Elm MVU, Cloud Firestore, tryb jasny i ciemny `dark:`, testy `make test_openspec`, `make elm_test`, `make e2e_test`).

## Impact
- Affected specs: `apiary-offer-and-promo-materials`
- Affected code: strona pasieki `/nazwa_pasieki`, ustawienia pasieki, generowanie/eksport QR/linków w Elm, tryb jasny i ciemny `dark:`, testy `make test_openspec`, `make elm_test`, `make e2e_test`.
```

### `specs/apiary-offer-and-promo-materials/spec.md`
```markdown
# Spec: Wsparcie oferty pasieki i materiałów promocyjnych z QR/NFC

## ADDED Requirements

### Requirement: Prezentacja oferty pasieki na stronie `/nazwa_pasieki`
Strona pasieki (`/nazwa_pasieki`) MUSI umożliwiać czytelne zaprezentowanie aktualnej oferty pasieki (np. dostępnych miodów oraz danych kontaktowych) wraz z treścią Markdown i zdjęciem pasieki.

#### Scenario: Wyświetlenie oferty i kontaktu na stronie pasieki
- **WHEN** odwiedzający otworzy stronę pasieki (`/nazwa_pasieki`)
- **THEN** widzi aktualną treść oferty/notatki pasieki, dane kontaktowe oraz zdjęcie pasieki w spójnym układzie w trybie jasnym i ciemnym (`dark:`)

---

### Requirement: Przygotowanie kodu QR / linku dla materiałów promocyjnych pasieki
Aplikacja MUSI umożliwiać łatwe pozyskanie linku oraz kodu QR powiązanego ze stroną pasieki (`/nazwa_pasieki`) lub mapowaniem QR/NFC do wykorzystania w materiałach drukowanych.

#### Scenario: Pobranie lub wyświetlenie kodu QR dla strony pasieki
- **WHEN** właściciel pasieki otworzy opcje udostępniania/promocji swojej strony pasieki
- **THEN** otrzymuje gotowy adres oraz kod QR prowadzący do strony pasieki lub zmapowanego celu
```

---

## CHANGE: `per-client-deployment-and-aliases`

### `proposal.md`
```markdown
# Change: Wdrożenie per klient (single-tenant) oraz aliasy środowisk jako opcja uzupełniająca

## Why
Domyślnym i rekomendowanym modelem dla BeeLog jest pojedyncze wdrożenie współdzielone (*multi-tenant*), jednak w uzasadnionych przypadkach (np. dedykowane środowisko klienta, pełna izolacja danych lub osobne rozliczanie) może być potrzebne wdrożenie per klient (*single-tenant*) bez rozwidlania logiki aplikacji.

## What Changes
- Zdefiniowanie wymagań dla konfiguracji i wdrożeń per klient (*single-tenant*) jako opcji uzupełniającej obok głównej instancji współdzielonej (*multi-tenant*).
- Ujednolicenie podejścia do aliasów środowisk i konfiguracji budowania frontendu PWA (Elm + Vite) oraz backendu (Firebase).
- Uwzględnienie narzutu utrzymaniowego, aktualizacji i limitów projektów przy podejmowaniu decyzji o osobnym wdrożeniu.

## Impact
- Affected specs: `per-client-deployment`
- Affected code: konfiguracja środowisk/builda (Vite, Firebase, `Makefile` / skrypty wdrożeniowe), dokumentacja wdrożeniowa, testy `make test_openspec`, `make elm_test`, `make e2e_test`.
```

### `specs/per-client-deployment/spec.md`
```markdown
# Spec: Wdrożenie per klient (single-tenant) oraz aliasy środowisk

## ADDED Requirements

### Requirement: Oddzielenie konfiguracji środowiska od kodu aplikacji PWA
Kod frontendu PWA w **BeeLog** (Elm + Vite) MUSI umożliwiać budowanie i wdrażanie z konfiguracją właściwą dla danego środowiska/wdrożenia bez twardego wiązania logiki aplikacji z pojedynczym projektem.

#### Scenario: Wdrożenie dla domyślnego środowiska lub dedykowanego klienta
- **WHEN** aplikacja budowana jest pod wspólne wdrożenie lub pod dedykowane wdrożenie klienta
- **THEN** konfiguracja środowiska (np. projekt backendowy, alias wdrożenia) jest dostarczana bez modyfikacji logiki domenowej w Elm

---

### Requirement: Świadomy wybór między wdrożeniem współdzielonym (multi-tenant) a dedykowanym (single-tenant)
Przy planowaniu nowego wdrożenia MUSI być stosowany świadomy wybór między wspólną instancją dla wielu użytkowników a osobnym projektem/wdrożeniem per klient.

#### Scenario: Wybór wdrożenia dedykowanego dla klienta o szczególnych wymaganiach
- **WHEN** klient wymaga pełnej izolacji danych, własnego rozliczania/projektu lub dedykowanego wdrożenia
- **THEN** dopuszczalne jest uruchomienie osobnego wdrożenia per klient przy uwzględnieniu narzutu na aktualizacje, utrzymanie i limity projektów
```

---

## CHANGE: `allowed-emails-login-restriction`

### `proposal.md`
```markdown
# Change: Ograniczenie logowania tylko do dozwolonych adresów e-mail (allowlist)

## Why
Podczas testów, zamkniętych wdrożeń lub kontrolowanego udostępniania aplikacji BeeLog (PWA w Elm MVU + Firebase Auth + Cloud Firestore) konieczne jest ograniczenie dostępu do części wymagającej logowania wyłącznie do użytkowników z listy dozwolonych adresów e-mail (*allowlist*), przy jednoczesnym zachowaniu publicznego dostępu do widoków niewymagających logowania (np. `/nazwa_pasieki` oraz „Nasze pasieki”).

## What Changes
- Wprowadzenie listy dozwolonych adresów e-mail (*allowlist*) weryfikującej, czy zalogowany użytkownik ma prawo korzystać z części wymagającej autoryzacji.
- Blokowanie dostępu użytkownikom spoza listy po próbie logowania (np. Google Sign-In) z wyświetleniem czytelnego komunikatu o braku uprawnień oraz możliwością wylogowania.
- Egzekwowanie ograniczenia dostępu również po stronie reguł bezpieczeństwa Cloud Firestore (`firestore.rules`), aby nieuprawnione konta nie mogły odczytywać ani zapisywać chronionych danych.
- Zachowanie pełnego działania widoków publicznych bez logowania oraz spójności z trybem jasnym i ciemnym (`dark:`) i testami (`make test_openspec`, `make elm_test`, `make e2e_test`).

## Impact
- Affected specs: `allowed-emails-login-restriction`
- Affected code: przepływ autoryzacji w Elm i warstwie Firebase Auth (JS/ports), ekran/komunikat odmowy dostępu (`dark:`), reguły bezpieczeństwa `firestore.rules`, ewentualna konfiguracja/zarządzanie listą dozwolonych e-maili, testy `make test_openspec`, `make elm_test`, `make e2e_test`.
```

### `specs/allowed-emails-login-restriction/spec.md`
```markdown
# Spec: Ograniczenie logowania tylko do dozwolonych adresów e-mail (allowlist)

## ADDED Requirements

### Requirement: Weryfikacja logowania wobec listy dozwolonych adresów e-mail
Aplikacja **BeeLog** MUSI weryfikować adres e-mail logującego się użytkownika względem skonfigurowanej listy dozwolonych adresów e-mail (*allowlist*, bez rozróżniania wielkości liter).

#### Scenario: Logowanie użytkownika z dozwolonym adresem e-mail
- **WHEN** użytkownik loguje się kontem, którego adres e-mail znajduje się na liście dozwolonych adresów
- **THEN** aplikacja przyznaje dostęp do chronionych widoków i danych użytkownika

#### Scenario: Próba logowania użytkownika spoza listy dozwolonych adresów
- **WHEN** użytkownik loguje się kontem, którego adres e-mail nie znajduje się na liście dozwolonych adresów
- **THEN** aplikacja nie dopuszcza go do chronionych widoków, wyświetla czytelny komunikat o braku dostępu w trybie jasnym i ciemnym (`dark:`) oraz umożliwia wylogowanie

---

### Requirement: Egzekwowanie ograniczenia dostępu w regułach bezpieczeństwa bazy danych
Ograniczenie dostępu do chronionych danych w Cloud Firestore MUSI być egzekwowane także po stronie reguł bezpieczeństwa (`firestore.rules`), niezależnie od warstwy interfejsu użytkownika.

#### Scenario: Próba odczytu lub zapisu chronionych danych przez konto spoza allowlisty
- **WHEN** uwierzytelnione konto spoza listy dozwolonych adresów próbuje odczytać lub zapisać chronione dokumenty w Firestore
- **THEN** reguły bezpieczeństwa Firestore odrzucają operację

---

### Requirement: Zachowanie dostępu do widoków publicznych bez logowania
Włączenie ograniczenia logowania do dozwolonych adresów e-mail NIE MOŻE blokować publicznych stron i widoków niewymagających logowania (takich jak `/nazwa_pasieki` oraz publiczny katalog „Nasze pasieki”).

#### Scenario: Odwiedzenie strony publicznej bez logowania
- **WHEN** niezalogowany odwiedzający otwiera widok publiczny niewymagający logowania
- **THEN** strona działa poprawnie bez wymuszania obecności na liście dozwolonych adresów e-mail
```

### `notes_and_questions.md`
- **Do sprawdzenia przez AI w kodzie:** przepływ Firebase Auth w Elm/JS (`onAuthStateChanged`, logout), obecna struktura `firestore.rules`, widoki publiczne vs wymagające logowania, obsługa trybu `dark:`.
- **Do decyzji przy implementacji:** źródło i sposób edycji listy dozwolonych e-maili (kolekcja Firestore, konfiguracja środowiska czy panel admina), przełącznik włącz/wyłącz allowlistę per środowisko, automatyczne dopuszczanie e-maili dodanych w sekcji „Udostępnij” pasieczyska.

---

## CHANGE: `apiary-nfc-link`

### `proposal.md`
```markdown
# Change: Dodanie linku NFC dla danego pasieczyska

## Why
W aplikacji BeeLog obsługa tagów/linków NFC działa dla uli, a w notatkach pojawia się też pomysł na stronę pasieki (`/nazwa_pasieki`) oraz dynamiczne kody QR mapowane do linków NFC. Dodanie możliwości przypisania lub zapisania linku NFC bezpośrednio dla danego pasieczyska pozwala szybko identyfikować całe pasieczysko tagiem NFC w terenie oraz spina je z pozostałymi funkcjami NFC/QR.

## What Changes
- Dodanie obsługi linku/identyfikatora NFC na poziomie modelu i ustawień/widoku konkretnego pasieczyska.
- Umożliwienie przypisania, edycji, skopiowania/odczytu lub wyczyszczenia linku NFC przypisanego do danego pasieczyska.
- Zapewnienie spójności z istniejącym ekosystemem BeeLog (Elm MVU, Cloud Firestore, Web NFC API, tryb jasny i ciemny `dark:`, testy `make test_openspec`, `make elm_test`, `make e2e_test`).

## Impact
- Affected specs: `apiary-nfc-link`
- Affected code: model pasieczyska i jego zapis/odczyt w Elm oraz Firestore, widok/ustawienia pasieczyska, integracja Web NFC / obsługa linków, tryb jasny i ciemny `dark:`, testy `make test_openspec`, `make elm_test`, `make e2e_test`.
```

### `specs/apiary-nfc-link/spec.md`
```markdown
# Spec: Link NFC dla danego pasieczyska

## ADDED Requirements

### Requirement: Przypisanie i przechowywanie linku NFC dla pasieczyska
Aplikacja **BeeLog** MUSI umożliwiać przypisanie, wyświetlenie, aktualizację oraz usunięcie linku lub identyfikatora NFC powiązanego z konkretnym pasieczyskiem.

#### Scenario: Zapisanie linku NFC dla pasieczyska
- **WHEN** użytkownik w konfiguracji lub widoku danego pasieczyska zapisze link lub identyfikator NFC
- **THEN** link NFC zostaje zapisany dla tego pasieczyska i jest widoczny po ponownym otwarciu pasieczyska

#### Scenario: Usunięcie lub zmiana linku NFC pasieczyska
- **WHEN** użytkownik zmieni lub usunie link NFC przypisany do pasieczyska
- **THEN** pasieczysko odzwierciedla zaktualizowany stan linku NFC bez wpływu na inne pasieczyska

---

### Requirement: Spójność działania i interfejsu (`dark:`)
Obsługa linku NFC dla pasieczyska MUSI być spójna z istniejącą obsługą NFC oraz ze stroną pasieki / dynamicznymi kodami QR (jeśli są powiązane) i działać czytelnie w trybie jasnym oraz ciemnym (`dark:`).

#### Scenario: Widoczność i obsługa linku NFC w trybie jasnym i ciemnym
- **WHEN** użytkownik przegląda lub edytuje link NFC pasieczyska w trybie jasnym lub ciemnym (`dark:`)
- **THEN** pola, przyciski akcji oraz komunikaty o stanie linku NFC są czytelne i spójne z interfejsem aplikacji
```

### `notes_and_questions.md`
- **Do sprawdzenia przez AI w kodzie:** format linków/tagów NFC w ułach, obsługa Web NFC i wejścia z linku w Elm/JS, miejsce edycji/ustawień pasieczyska i style `dark:`.
- **Do decyzji przy implementacji:** źródło linku NFC pasieczyska (wpis ręczny, automatyczne generowanie czy odczyt/zapis fizycznego tagu NFC), docelowy widok po otwarciu linku (lista uli pasieczyska czy publiczna strona `/nazwa_pasieki`) oraz rola jako cel dynamicznych kodów QR.

---

## CHANGE: `project-documentation-and-features-guide`

### `proposal.md`
```markdown
# Change: Dodanie kompleksowej dokumentacji całego projektu oraz opisu działania poszczególnych funkcji

## Why
Aplikacja BeeLog (PWA w Elm MVU + Vite + Firebase) rozwija się o kolejne moduły i funkcje (zarządzanie pasieczyskami i ulami, trutowiska i uliki weselne, hodowla matek, NFC, dyktowanie głosowe, drag-and-drop, ustawienia, a także planowane funkcje jak dynamiczne kody QR, strona pasieki `/nazwa_pasieki`, katalog „Nasze pasieki”, udostępnianie pasieczysk, eksport CSV czy analizy). Spójna, aktualna dokumentacja całego projektu oraz przejrzysty opis działania poszczególnych funkcji ułatwiają pracę z repozytorium, wdrażanie nowych zmian przez zespół oraz agentów AI i orientację w możliwościach aplikacji.

## What Changes
- Utworzenie lub uporządkowanie dokumentacji obejmującej cały projekt BeeLog (architektura, stos technologiczny, struktura repozytorium, uruchamianie, konfiguracja środowiska/Firebase oraz testy).
- Dodanie szczegółowego opisu działania poszczególnych funkcji aplikacji (z podziałem na moduły i scenariusze użycia, w tym tryb jasny i ciemny `dark:` oraz ograniczenia/specyfikę działania w terenie).
- Zapewnienie spójności dokumentacji z istniejącymi plikami repozytorium (np. `README.md`, `AGENTS.md`, `CHANGELOG.md`, `Makefile`, `openspec/`) oraz walidacją testową (`make test_openspec`, `make elm_test`, `make e2e_test`).

## Impact
- Affected specs: `project-documentation-and-features-guide`
- Affected code: pliki dokumentacji w repozytorium (np. `README.md` oraz dedykowany katalog/pliki dokumentacji projektu i funkcji), specyfikacje/zmiany OpenSpec, testy walidacyjne (`make test_openspec`, `make elm_test`, `make e2e_test`).
```

### `specs/project-documentation-and-features-guide/spec.md`
```markdown
# Spec: Dokumentacja całego projektu i opis działania poszczególnych funkcji

## ADDED Requirements

### Requirement: Dokumentacja całościowa projektu BeeLog
Projekt **BeeLog** MUSI posiadać czytelną i spójną dokumentację opisującą cały system, w tym stos technologiczny (Elm MVU, Vite, Firebase, PWA), strukturę katalogów/plików, konfigurację, uruchamianie lokalne/emulatorowe oraz uruchamianie testów.

#### Scenario: Zapoznanie się z całością projektu przez dewelopera lub agenta AI
- **WHEN** osoba rozwijająca projekt lub agent AI otworzy dokumentację projektu BeeLog
- **THEN** uzyskuje kompletny przegląd architektury, narzędzi, konfiguracji oraz komend rozwojowych i testowych

---

### Requirement: Opis działania poszczególnych funkcji aplikacji
Dokumentacja MUSI zawierać osobny, przejrzysty opis tego, co robią poszczególne funkcje aplikacji **BeeLog** (m.in. pasieczyska i ule, trutowiska i uliki weselne ze stanami `(B)`, `(M)`, `(N)`, `(UNC)`, filtrowanie stanów, ustawienia per użytkownik, zmiana kolejności kafelków, tagi NFC, dyktowanie głosowe notatek, tryb ciemny `dark:` oraz odnośniki do zaplanowanych funkcji).

#### Scenario: Sprawdzenie działania wybranej funkcji w dokumentacji
- **WHEN** użytkownik, współtwórca lub agent AI szuka informacji o tym, jak działa konkretna funkcja w BeeLogu
- **THEN** dokumentacja opisuje cel funkcji, kluczowe akcje/stany oraz kontekst użycia w czytelny sposób

---

### Requirement: Aktualność i zgodność z repozytorium oraz walidacją OpenSpec
Dokumentacja projektu i opis funkcji MUSZĄ pozostawać spójne z kodem, konfiguracją oraz specyfikacjami OpenSpec i przechodzić walidację w ramach testów projektu.

#### Scenario: Aktualizacja funkcji lub specyfikacji OpenSpec
- **WHEN** w aplikacji BeeLog dodana lub zmieniona zostanie funkcja albo zaktualizowana specyfikacja OpenSpec
- **THEN** odpowiednia część dokumentacji projektu oraz opis funkcji jest aktualizowana, aby odzwierciedlać aktualny stan systemu
```

---

## CHANGE: `todo-view-issues-navigation`

### `proposal.md`
```markdown
# Change: Dodanie widoku „To-Do” z listą działań do zrobienia oraz nawigacją do ula lub serii hodowlanej

## Why
Podczas zarządzania pasieką i hodowlą matek w aplikacji BeeLog pszczelarz potrzebuje jednego, zbiorczego widoku „To-Do” (działań do zrobienia), w którym wylistowane są wykryte lub zgłoszone problemy z krótkim opisem co jest nie tak, a kliknięcie konkretnej pozycji od razu przenosi do powiązanego ula lub serii hodowlanej — bez konieczności ręcznego szukania ich po pasieczyskach i seriach.

## What Changes
- Dodanie nowego widoku „To-Do” prezentującego listę działań/problemów do zrobienia.
- Wyświetlanie przy każdej pozycji krótkiego opisu informującego, co jest nie tak, oraz powiązania z konkretnym ulem albo serią hodowlaną.
- Obsługa kliknięcia/wyboru pozycji na liście „To-Do”, która przenosi użytkownika bezpośrednio do widoku danego ula albo danej serii hodowlanej.
- Zapewnienie spójności z ekosystemem BeeLog (Elm MVU, Cloud Firestore, tryb jasny i ciemny `dark:`, testy `make test_openspec`, `make elm_test`, `make e2e_test`).

## Impact
- Affected specs: `todo-view-issues-navigation`
- Affected code: nawigacja i model stanu w Elm (nowy widok „To-Do”, obsługa przejścia do ula oraz do serii hodowlanej), źródła pozycji do zrobienia / reguły lub dane w Elm i Firestore, style Tailwind CSS (`dark:`), testy `make test_openspec`, `make elm_test`, `make e2e_test`.
```

### `specs/todo-view-issues-navigation/spec.md`
```markdown
# Spec: Widok „To-Do” z listą działań/problemów i nawigacją do ula lub serii hodowlanej

## ADDED Requirements

### Requirement: Widok „To-Do” z listą problemów i krótkim opisem
Aplikacja **BeeLog** MUSI udostępniać widok „To-Do” zawierający listę działań do zrobienia, w której każda pozycja posiada krótki opis wskazujący, co jest nie tak.

#### Scenario: Wyświetlenie listy problemów w widoku „To-Do”
- **WHEN** użytkownik otworzy widok „To-Do” i istnieją pozycje do zrobienia
- **THEN** aplikacja wyświetla listę pozycji, gdzie każda pozycja prezentuje krótki opis problemu oraz informację o powiązanym zasobie (ulu lub serii hodowlanej) w trybie jasnym i ciemnym (`dark:`)

#### Scenario: Brak problemów na liście „To-Do”
- **WHEN** użytkownik otworzy widok „To-Do” i nie ma żadnych pozycji do zrobienia
- **THEN** widok wyświetla czytelny komunikat o braku zadań/problemów bez błędów działania

---

### Requirement: Nawigacja z pozycji „To-Do” do powiązanego ula lub serii hodowlanej
Kliknięcie pozycji w widoku „To-Do” MUSI przenosić użytkownika bezpośrednio do odpowiedniego ula (jeśli pozycja dotyczy ula) albo do odpowiedniej serii hodowlanej (jeśli pozycja dotyczy serii hodowlanej).

#### Scenario: Przejście do ula z listy „To-Do”
- **WHEN** użytkownik kliknie pozycję na liście „To-Do” powiązaną z konkretnym ulem
- **THEN** aplikacja nawiguje bezpośrednio do widoku tego ula

#### Scenario: Przejście do serii hodowlanej z listy „To-Do”
- **WHEN** użytkownik kliknie pozycję na liście „To-Do” powiązaną z konkretną serią hodowlaną
- **THEN** aplikacja nawiguje bezpośrednio do widoku tej serii hodowlanej
```

### `notes_and_questions.md`
- **Do sprawdzenia przez AI w kodzie:** routing/nawigacja między widokami w Elm, modele uli, ulików weselnych i serii hodowlanych, pola mogące sygnalizować problem.
- **Do decyzji przy implementacji:** źródło pozycji „To-Do” (automatyczne reguły na podstawie stanów vs ręczne zadania vs oba), lista konkretnych problemów na start oraz sposób oznaczania pozycji jako rozwiązanej/zamkniętej.

---

## CHANGE: `database-schema-optimization-and-load-testing`

### `proposal.md`
```markdown
# Change: Optymalizacja schematu bazy danych pod kątem szybkości i kosztu zapytań oraz testy wydajnościowe dla skali produkcyjnej

## Why
Wraz ze wzrostem liczby pasieczysk, uli towarowych, ulików weselnych oraz serii hodowli matek schemat bazy danych (Cloud Firestore) oraz sposób pobierania i zapisywania danych w aplikacji BeeLog muszą zapewniać krótki czas ładowania widoków i niskie zużycie odczytów/zapisów. Równocześnie potrzebny jest powtarzalny zestaw testów wydajnościowych weryfikujących zachowanie aplikacji przy dużych wolumenach danych.

## What Changes
- Przegląd i optymalizacja struktury dokumentów/kolekcji oraz zapytań w bazie danych (rozdzielenie danych potrzebnych do szybkiego renderowania list/kafelków od szczegółów i historii ładowanych na żądanie, indeksy, unikanie zbędnych odczytów/zapisów).
- Wprowadzenie procedur i testów wydajnościowych (generator danych testowych + scenariusze pomiarowe) obejmujących co najmniej dwa kluczowe profile skali:
  - **Profil hodowlany:** 10 pszczelarzy, po 200 ulików Mini Plus na pszczelarza (łącznie 2 000 ulików) oraz po 3 serie hodowli matek na pszczelarza (łącznie 30 serii),
  - **Profil towarowy:** 30 pszczelarzy, po 100 uli towarowych na pszczelarza (łącznie 3 000 uli).
- Zachowanie spójności z architekturą BeeLog (Elm MVU, Vite, Cloud Firestore, tryb jasny i ciemny `dark:`, testy `make test_openspec`, `make elm_test`, `make e2e_test`).

## Impact
- Affected specs: `database-schema-optimization`
- Affected code: warstwa dostępu do Cloud Firestore i dekodery/enkodery w Elm/JS, `firestore.indexes.json` oraz `firestore.rules`, skrypty/testy wydajnościowe i e2e, dokumentacja schematu danych, testy `make test_openspec`, `make elm_test`, `make e2e_test`.
```

### `specs/database-schema-optimization/spec.md`
```markdown
# Spec: Optymalizacja schematu bazy danych oraz testy wydajnościowe

## ADDED Requirements

### Requirement: Optymalizacja schematu danych pod kątem szybkości i oszczędności zapytań
Schemat bazy danych oraz warstwa zapytań w **BeeLog** MUSZĄ wspierać szybkie ładowanie widoków i list bez pobierania zbędnych danych naraz oraz ograniczać liczbę nadmiarowych odczytów i zapisów.

#### Scenario: Ładowanie widoku listy przy dużej liczbie uli lub ulików weselnych
- **WHEN** użytkownik otwiera widok listy uli towarowych lub ulików weselnych (np. kilkaset pozycji w pasiece/trutowisku)
- **THEN** aplikacja renderuje widok sprawnie, opierając się na lekkich danych listy/stanów i pobierając szczegóły tylko dla wybranego elementu lub z odpowiednim filtrowaniem

#### Scenario: Aktualizacja pojedynczego elementu lub statusu
- **WHEN** użytkownik zmienia status ulika weselnego, zapisuje notatkę lub aktualizuje parametry ula/serii
- **THEN** zapis dotyczy adekwatnego zakresu danych bez pełnego przeładowywania niepowiązanych zasobów

---

### Requirement: Scenariusze testów wydajnościowych dla skali hodowlanej i towarowej
Projekt MUSI posiadać powtarzalny sposób testowania wydajności na realistycznych wolumenach danych, obejmujący co najmniej dwa profile obciążenia:
- **Profil hodowlany:** 10 pszczelarzy, po 200 ulików Mini Plus (2 000 ulików) oraz po 3 serie hodowli matek na pszczelarza (30 serii),
- **Profil towarowy:** 30 pszczelarzy, po 100 uli towarowych (3 000 uli).

#### Scenario: Uruchomienie testu wydajności dla profilu 10 pszczelarzy × 200 Mini Plus + 3 serie
- **WHEN** uruchamiany jest test wydajności z zestawem danych odpowiadającym 10 pszczelarzom, 200 ulikom Mini Plus na pszczelarza i 3 seriom hodowli matek na pszczelarza
- **THEN** mierzony jest czas ładowania widoków, filtrowania/przełączania stanów oraz reakcji interfejsu i liczba operacji na bazie danych

#### Scenario: Uruchomienie testu wydajności dla profilu 30 pszczelarzy × 100 uli towarowych
- **WHEN** uruchamiany jest test wydajności z zestawem danych odpowiadającym 30 pszczelarzom i 100 ulom towarowym na pszczelarza
- **THEN** mierzony jest czas renderowania pasieczysk i list uli, otwierania ula oraz zapisu zmian i liczba operacji na bazie danych
```

---

## CHANGE: `sync-readme-and-ai-readme-rule`

### `proposal.md`
```markdown
# Change: Aktualizacja README do obecnego stanu kodu oraz wprowadzenie zasady aktualizacji README przy każdym zadaniu realizowanym przez AI

## Why
W miarę rozwoju aplikacji BeeLog (PWA w Elm MVU + Vite + Firebase) dokumentacja w `README.md` może nie odzwierciedlać bieżącego stanu kodu, struktur, konfiguracji czy nowych funkcji. Ponadto bez wyraźnej zasady dla agentów AI przy kolejnych zadaniach `README.md` łatwo się dezaktualizuje. Uporządkowanie `README.md` względem obecnego kodu oraz wprowadzenie wymogu jego aktualizacji przy każdym zadaniu wykonywanym przez AI utrzymuje dokumentację na bieżąco.

## What Changes
- Przegląd i aktualizacja `README.md` tak, aby odpowiadał obecnemu stanowi kodu, architektury, funkcji, konfiguracji środowiska/Firebase oraz komend uruchomieniowych i testowych w repozytorium.
- Wprowadzenie zasady/wymagania dla agentów AI (np. w `AGENTS.md` / wytycznych projektowych i specyfikacji), aby każde zadanie realizowane przez AI weryfikowało i w razie potrzeby aktualizowało `README.md` (oraz spójną dokumentację/specyfikacje).
- Zachowanie spójności z ekosystemem BeeLog (Elm MVU, Vite, Firebase, tryb jasny i ciemny `dark:`, testy `make test_openspec`, `make elm_test`, `make e2e_test`).

## Impact
- Affected specs: `readme-sync-and-ai-rule`
- Affected code: `README.md`, instrukcje/wytyczne dla AI w repozytorium (np. `AGENTS.md`), specyfikacje/zmiany OpenSpec, testy walidacyjne (`make test_openspec`, `make elm_test`, `make e2e_test`).
```

### `specs/readme-sync-and-ai-rule/spec.md`
```markdown
# Spec: Aktualizacja README do obecnego kodu oraz zasada aktualizacji README przez AI

## ADDED Requirements

### Requirement: Doprowadzenie README.md do zgodności z obecnym kodem
Plik `README.md` w repozytorium **BeeLog** MUSI zostać zaktualizowany tak, aby odpowiadał aktualnemu stanowi kodu, modułów, konfiguracji, funkcji oraz komend rozwojowych i testowych.

#### Scenario: Zaktualizowanie README.md na podstawie obecnego kodu
- **WHEN** przeprowadzana jest aktualizacja `README.md` względem bieżącego kodu repozytorium
- **THEN** opis funkcji, architektury, konfiguracji oraz uruchamiania/testów w `README.md` jest zgodny z rzeczywistym stanem projektu i nie zawiera nieaktualnych informacji

---

### Requirement: Obowiązek aktualizacji README przy każdym zadaniu realizowanym przez AI
Każde zadanie wdrażające zmiany w projekcie realizowane przez agenta AI MUSI obejmować sprawdzenie, czy zmiana wpływa na `README.md`, oraz aktualizację `README.md`, gdy zmieniają się funkcje, konfiguracja, struktura, komendy lub opisane zachowanie aplikacji.

#### Scenario: Zadanie realizowane przez AI zmienia funkcję, konfigurację lub strukturę projektu
- **WHEN** agent AI wykonuje zadanie zmieniające lub dodające funkcję, opcję konfiguracji, komendę albo strukturę repozytorium
- **THEN** agent AI aktualizuje również `README.md` w ramach tego samego zadania, aby dokumentacja pozostała spójna z kodem

#### Scenario: Zadanie realizowane przez AI nie wpływa na treść README.md
- **WHEN** agent AI wykonuje drobną zmianę, która nie zmienia zachowania opisanego w `README.md`, funkcji, konfiguracji ani komend
- **THEN** agent AI weryfikuje `README.md` i pozostawia go bez zbędnych zmian, potwierdzając zgodność
```

---

## CHANGE: `grill-me-skill-for-openspec`

### `proposal.md`
```markdown
# Change: Wprowadzenie skilla / zasady „Grill me” dla każdego kolejnego OpenSpeca

## Why
Przy tworzeniu kolejnych specyfikacji OpenSpec dla aplikacji BeeLog ogólny opis pomysłu często kryje niejednoznaczności dotyczące zachowania w terenie (PWA, NFC, tryb ciemny `dark:`), modelu danych w Elm i Cloud Firestore, reguł bezpieczeństwa, przypadków brzegowych oraz kosztu odczytów/zapisów. Zastosowanie stałego podejścia „Grill me” (dociekliwego przepytywania i kwestionowania założeń) przed zamknięciem lub wdrożeniem każdego nowego OpenSpeca poprawia jakość specyfikacji i ogranicza poprawki podczas implementacji.

## What Changes
- Zdefiniowanie reguły/skilla „Grill me” stosowanego obowiązkowo przy tworzeniu lub rozwijaniu każdego kolejnego OpenSpeca w projekcie BeeLog.
- Ustrukturyzowanie procesu „Grill me” tak, aby systematycznie wyłapywał luki w wymaganiach, niejasności produktowe, przypadki brzegowe (*edge cases*), wpływ na model danych/wydajność, bezpieczeństwo oraz spójność z istniejącymi funkcjami.
- Podział pytań z procesu „Grill me” na pytania, na które agent AI potrafi odpowiedzieć samodzielnie na podstawie kodu repozytorium, oraz konkretne pytania decyzyjne do użytkownika.

## Impact
- Affected specs: `grill-me-skill-for-openspec`
- Affected code: wytyczne/skille dla agenta AI (np. `AGENTS.md` / katalog skilli lub szablonów OpenSpec), proces przygotowania specyfikacji w `openspec/`, testy walidacyjne `make test_openspec`.
```

### `specs/grill-me-skill-for-openspec/spec.md`
```markdown
# Spec: Skill „Grill me” przy tworzeniu każdego kolejnego OpenSpeca

## ADDED Requirements

### Requirement: Obowiązkowa sesja „Grill me” przy każdym nowym OpenSpecu
Przy przygotowywaniu lub doprecyzowywaniu każdego kolejnego OpenSpeca dla **BeeLog** proces MUSI obejmować krytyczną analizę założeń (*Grill me*), wskazującą luki, niejasności, przypadki brzegowe (*edge cases*) oraz granice zakresu zmiany przed uznaniem specyfikacji za gotową lub rozpoczęciem implementacji.

#### Scenario: Przygotowanie nowego pomysłu lub specyfikacji OpenSpec
- **WHEN** zgłaszany jest nowy pomysł lub tworzona jest nowa propozycja OpenSpec w projekcie BeeLog
- **THEN** generowany jest zestaw dociekliwych pytań i ryzyk obejmujących m.in. przepływ użytkownika w terenie, tryb jasny i ciemny (`dark:`), model danych (Elm / Cloud Firestore), liczbę odczytów/zapisów, integrację z istniejącymi modułami oraz przypadki brzegowe

---

### Requirement: Podział pytań na analizę kodu przez AI oraz decyzje użytkownika
Pytania wynikające z procesu „Grill me” MUSZĄ być jasno rozdzielone na:
1. pytania techniczne, na które agent AI odpowie samodzielnie mając dostęp do kodu repozytorium,
2. pytania produktowe/decyzyjne, na które odpowiada użytkownik przed lub w trakcie implementacji.

#### Scenario: Rozdzielenie odpowiedzialności za odpowiedzi podczas przygotowania i wdrażania OpenSpeca
- **WHEN** prezentowana jest analiza „Grill me” dla kolejnego OpenSpeca
- **THEN** pytania do weryfikacji w kodzie przez AI są wyraźnie oddzielone od pytań wymagających decyzji użytkownika
```

---

## CHANGE: `dynamic-qr-to-nfc-links`

### `proposal.md`
```markdown
# Change: Dynamiczne kody QR mapowane do linków NFC dla zasobów z NFC

## Why
Zasoby posiadające już kody/linki NFC w aplikacji BeeLog mogą wymagać wygodnego dostępu także przez kody QR, przy jednoczesnym zachowaniu elastyczności zmiany docelowego powiązania bez ponownego drukowania fizycznego kodu QR.

## What Changes
- Wprowadzenie obsługi dynamicznych kodów QR dla zasobów, które posiadają przypisane kody/linki NFC.
- Mapowanie dynamicznego kodu QR do linku / identyfikatora NFC danego zasobu z możliwością aktualizacji powiązania bez zmiany samego kodu QR.
- Obsługa odczytu/przejścia z kodu QR do powiązanego zasobu lub akcji NFC w aplikacji.

## Impact
- Affected specs: `dynamic-qr-nfc-mapping`
- Affected code: model danych zasobów i mapowań QR -> link NFC (Elm / Firestore), widoki zarządzania zasobami i NFC, testy `make test_openspec`, `make elm_test`, `make e2e_test`.
```

### `specs/dynamic-qr-nfc-mapping/spec.md`
```markdown
# Spec: Dynamiczne kody QR mapowane do linków NFC

## ADDED Requirements

### Requirement: Ograniczenie do zasobów posiadających kod/link NFC
Funkcjonalność dynamicznych kodów QR MUSI być dostępna dla zasobów, które posiadają przypisany kod lub link NFC.

#### Scenario: Zasób posiada przypisany kod/link NFC
- **WHEN** użytkownik przegląda lub konfiguruje zasób posiadający przypisany kod/link NFC
- **THEN** zasób może mieć powiązany dynamiczny kod QR mapowany do tego linku NFC

---

### Requirement: Dynamiczne mapowanie kodu QR do linku NFC
Każdy dynamiczny kod QR MUSI mapować się do docelowego linku lub identyfikatora NFC zasobu w sposób umożliwiający zmianę mapowania bez konieczności generowania nowego kodu QR.

#### Scenario: Aktualizacja mapowania bez zmiany kodu QR
- **WHEN** mapowanie dynamicznego kodu QR zostanie zaktualizowane na inny link/tag NFC zasobu
- **THEN** ten sam kod QR prowadzi do zaktualizowanego powiązania NFC bez potrzeby ponownego drukowania etykiety QR
```

### `notes_and_questions.md`
- **Do sprawdzenia przez AI w kodzie:** format linków/tagów NFC dla uli/pasieczysk w Elm i Firestore, routing wejścia po URL w Elm/Vite, struktura reguł Firestore.
- **Do decyzji przy implementacji:** format identyfikatora QR, miejsce przechowywania mapowania (`qrId -> nfcLink`), przepływ użytkownika po zeskanowaniu QR na urządzeniach bez NFC (np. iOS/desktop).

---

## CHANGE: `apiary-public-page-and-directory` (Pomysł do przełożenia na OpenSpec)

### `proposal.md`
```markdown
# Change: Publiczna strona pasieki (/nazwa_pasieki) oraz katalog „Nasze pasieki”

## Why
Pszczelarze korzystający z BeeLog chcą mieć prostą publiczną wizytówkę swojej pasieki pod adresem `/nazwa_pasieki` (do podpięcia pod NFC i kody QR) oraz możliwość dobrowolnej prezentacji lokalizacji pasieki na publicznej liście i mapie „Nasze pasieki” bez konieczności logowania przez odwiedzających.

## What Changes
- Dodanie publicznej strony pasieki dostępnej bez logowania pod adresem `/nazwa_pasieki` z treścią w Markdown (np. opis pasieki, adres, kontakt, dostępne miody) oraz obsługą 1 zdjęcia pasieki.
- Dodanie dedykowanej sekcji w Ustawieniach do konfiguracji treści strony pasieki, zdjęcia, adresu i numeru telefonu (bez e-maila) oraz pola wyboru „opublikuj dane mojej pasieki”.
- Możliwość mapowania adresu `/nazwa_pasieki` na tag NFC oraz kod QR.
- Dodanie publicznego widoku „Nasze pasieki” (bez logowania) z listą pasiek i mapą, z limitem maksymalnie 1 adresu na użytkownika.

## Impact
- Affected specs: `apiary-public-page-and-directory`
- Affected code: routing publiczny w Elm, widok `/nazwa_pasieki`, widok „Nasze pasieki” z mapą, Ustawienia użytkownika, obsługa zdjęcia (Storage/Firestore), `firestore.rules`, style `dark:`, testy `make test_openspec`, `make elm_test`, `make e2e_test`.
```

### `specs/apiary-public-page-and-directory/spec.md`
```markdown
# Spec: Publiczna strona pasieki (/nazwa_pasieki) oraz katalog „Nasze pasieki”

## ADDED Requirements

### Requirement: Strona pasieki `/nazwa_pasieki` w Markdown z 1 zdjęciem
Aplikacja **BeeLog** MUSI udostępniać publiczną stronę pasieki pod adresem `/nazwa_pasieki` renderującą treść w Markdown (np. adres, kontakt, dostępne miody) oraz maksymalnie 1 zdjęcie pasieki, z możliwością mapowania tego adresu na NFC i kod QR.

#### Scenario: Wyświetlenie strony pasieki przez odwiedzającego
- **WHEN** niezalogowany użytkownik otworzy adres `/nazwa_pasieki`
- **THEN** wyświetla się sformatowana treść Markdown oraz zdjęcie pasieki w trybie jasnym i ciemnym (`dark:`)

---

### Requirement: Publiczny katalog „Nasze pasieki” z listą i mapą
Aplikacja MUSI udostępniać widok „Nasze pasieki” bez logowania z listą oraz mapą pasiek użytkowników, którzy w Ustawieniach zaznaczyli opcję „opublikuj dane mojej pasieki” (maksymalnie 1 adres na użytkownika, z polami adresu i numeru telefonu, bez adresu e-mail).

#### Scenario: Publikacja danych pasieki w katalogu „Nasze pasieki”
- **WHEN** użytkownik w Ustawieniach uzupełni adres i numer telefonu (maksymalnie 1 adres) i zaznaczy „opublikuj dane mojej pasieki”
- **THEN** pasieka pojawia się na publicznej liście i mapie „Nasze pasieki” bez ujawniania adresu e-mail użytkownika
```

---

## CHANGE: `commercial-hives-button-colors` (Ustalenia kolorów przycisków)

### `proposal.md`
```markdown
# Change: Ujednolicenie kolorów przycisków w widoku pasieczysk i uli towarowych

## Why
Podczas pracy w terenie przyciski akcji w widoku pasieczysk i uli towarowych muszą jednoznacznie rozróżniać akcje podstawowe, destrukcyjne, obsługę tagów NFC oraz dyktowanie głosowe notatek w trybie jasnym i ciemnym (`dark:`).

## What Changes
- Zastosowanie koloru **ciemnozielonego** dla przycisków: dodawania/tworzenia nowego pasieczyska lub ula, edycji nazwy pasieczyska lub ula, zapisywania zmian w widoku ula (typ ramek, dane matki — opalitek, kolor, numer) oraz powrotu/nawigacji do innych widoków.
- Zastosowanie koloru **czerwonego** dla przycisków: usuwania ula lub pasieczyska oraz anulowania zmian w widoku ula.
- Zastosowanie koloru **niebieskiego** dla przycisków obsługi tagów NFC (przypisywanie/odczyt tagu z ula).
- Zastosowanie koloru **brązowego** dla przycisków dyktowania głosowego notatek (Speech-to-Text / zapis notatki).
- Zachowanie czytelnego kontrastu w trybie jasnym i ciemnym (`dark:`) oraz doprecyzowanie stylizacji zmiany kolejności kafelków (reordering / drag-and-drop).

## Impact
- Affected specs: `commercial-hives-button-colors`
- Affected code: widoki pasieczysk, listy uli oraz pojedynczego ula towarowego w Elm, klasy Tailwind CSS (`dark:`), testy `make test_openspec`, `make elm_test`, `make e2e_test`.
```

### `specs/commercial-hives-button-colors/spec.md`
```markdown
# Spec: Kolory przycisków w widoku pasieczysk i uli towarowych

## ADDED Requirements

### Requirement: Spójna kolorystyka akcji w widoku pasieczysk i uli towarowych
Przyciski w widoku pasieczysk i uli towarowych MUSZĄ stosować przypisane kolory semantyczne z zachowaniem wysokiego kontrastu w trybie jasnym i ciemnym (`dark:`):
- **ciemnozielony**: dodawanie/tworzenie pasieczyska lub ula, edycja nazwy pasieczyska lub ula, zapisywanie zmian w widoku ula, nawigacja/powrót,
- **czerwony**: usuwanie ula lub pasieczyska, anulowanie zmian,
- **niebieski**: obsługa tagów NFC,
- **brązowy**: dyktowanie głosowe notatek (Speech-to-Text).

#### Scenario: Wyświetlanie przycisków akcji w widoku ula towarowego
- **WHEN** użytkownik otwiera widok pasieczysk lub ula towarowego w trybie jasnym lub ciemnym (`dark:`)
- **THEN** przyciski mają kolory zgodne z przypisaną semantyką akcji i czytelny kontrast tekstu
```

---

## Dodatkowe źródła i czaty z notatnika (do uwzględnienia przy rozbudowie)

1. **Zarządzanie zasobami wychowu matek (`queen-rearing-resources`):**
   - Usunięcie przycisku „Ustawienia” z prawego górnego rogu widoku „Hodowla matek” i zastąpienie go przyciskiem „Zarządzaj zasobami”.
   - Nowy widok „Zarządzanie zasobami” z 3 zwijanymi sekcjami (CRUD — dodawanie, edycja, usuwanie):
     1. **Matki reproduktorki** (`numer ula`, `rasa i linia` z listy linii w ustawieniach np. `car. Galicja`, `cau. M`, `kolor opalitka`, `numer na opalitku`),
     2. **Startery** (`numer ula`),
     3. **Finishery** (`numer ula`).
2. **Wybór metod wychowu matek (`queen-rearing-methods`):**
   - Wybór metody w Ustawieniach (sekcja „Hodowla matek”) z opisem w polu `(i)`:
     - **Starter – Finisher** (wymaga startera i finishera),
     - **W bezmatku** (tylko starter, bez finishera — aż do przekładania do cieplarki),
     - **Doolittle / Prata** (tylko finisher).
3. **Analityka GA4 (`ga4-product-analytics`):**
   - Lekka warstwa zdarzeń analitycznych (np. `hive_saved`, `nfc_action`, `voice_note_saved`, `breeding_series_action`, `mating_nuc_status_changed`, `theme_toggled`) przez porty Elm + Vite z wyłączeniem dla `navigator.webdriver === true` w testach Playwright.
4. **Analiza przejścia na Supabase vs Firebase:**
   - Zestawienie kosztów i narzutu migracji obecnego stosu (Elm MVU + Vite + Firebase Auth + Cloud Firestore + Hosting) względem pozostania przy Firebase.