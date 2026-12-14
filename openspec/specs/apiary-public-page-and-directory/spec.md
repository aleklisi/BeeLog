# Apiary Public Page and Directory

## Purpose
Provides public beekeeper profiles accessible via a slug-based URL and a public directory of published profiles.

## Requirements

### Requirement: Model i przechowywanie publicznego profilu
BeeLog SHALL przechowywać publiczny profil pszczelarza w kolekcji Cloud Firestore `publicProfiles/{slug}`. Jeden użytkownik SHALL mieć co najwyżej jeden profil publiczny, niezależnie od liczby pasieczysk, a aktualny slug SHALL być przechowywany w prywatnym `users/{uid}` jako `publicProfileSlug`. Publiczny dokument SHALL NOT zawierać adresu e-mail, `ownerUid`, `location` ani danych innych pasieczysk.

#### Scenario: Struktura dokumentu profilu
- **WHEN** właściciel zapisuje profil publiczny
- **THEN** dokument zawiera pola `slug`, `displayName`, `descriptionMarkdown`, opcjonalne `photoDataUrl`, `addressText`, `phone` oraz `published` i `updatedAt`
- **AND** identyfikator dokumentu jest równy polu `slug`
- **AND** dokument nie zawiera `ownerUid`, adresu e-mail, współrzędnych geograficznych ani prywatnych danych pasieczysk

#### Scenario: Utworzenie profilu przez zalogowanego użytkownika
- **WHEN** zalogowany użytkownik po raz pierwszy zapisuje profil publiczny z poprawnym slugiem
- **THEN** w kolekcji `publicProfiles` powstaje dokument o identyfikatorze równym slugowi
- **AND** `users/{uid}.publicProfileSlug` wskazuje slug profilu, a `published` ma wartość `false`, dopóki użytkownik jawnie nie opublikuje profilu

#### Scenario: Jeden profil na użytkownika
- **WHEN** użytkownik mający już profil publiczny próbuje utworzyć drugi profil pod innym slugiem
- **THEN** aplikacja aktualizuje istniejący profil (lub wymaga zmiany sluga istniejącego profilu) i nie tworzy drugiego dokumentu dla tego samego właściciela wskazanego przez `users/{uid}.publicProfileSlug`

#### Scenario: Brak ujawniania danych prywatnych
- **WHEN** odwiedzający odczytuje opublikowany profil publiczny
- **THEN** otrzymuje wyłącznie pola profilu publicznego, bez identyfikatora właściciela
- **AND** nie otrzymuje adresu e-mail, identyfikatora innych pasieczysk ani danych uli

---

### Requirement: Walidacja i unikalność sluga
Slug SHALL być definiowany przez użytkownika, SHALL być globalnie unikalny poprzez identyfikator dokumentu i SHALL spełniać reguły formatu oraz listę slugów zarezerwowanych. Zmiana sluga SHALL zwolnić stary slug, SHALL NOT tworzyć przekierowania i SHALL wymagać potwierdzenia z ostrzeżeniem o utracie dotychczasowego linku NFC.

#### Scenario: Akceptacja poprawnego sluga
- **WHEN** użytkownik wpisuje slug `pasieka-lisiecka-2026`
- **THEN** aplikacja uznaje slug za poprawny i pozwala zapisać profil

#### Scenario: Odrzucenie niepoprawnego sluga
- **WHEN** użytkownik wpisuje slug zawierający wielkie litery, spacje, znaki diakrytyczne, myślnik na początku/końcu lub mniej niż 3 znaki
- **THEN** aplikacja blokuje zapis i wyświetla komunikat o dozwolonym formacie oraz długości 3–40 znaków

#### Scenario: Odrzucenie sluga zarezerwowanego
- **WHEN** użytkownik próbuje ustawić slug `nasze-pasieki`, `settings` lub inny slug z listy zarezerwowanej
- **THEN** aplikacja odrzuca slug i informuje, że jest zarezerwowany

#### Scenario: Kolizja slugów
- **WHEN** użytkownik próbuje zapisać slug, który należy już do innego profilu
- **THEN** aplikacja odrzuca zapis i informuje, że slug jest już zajęty
- **AND** nie nadpisuje cudzego dokumentu

#### Scenario: Zmiana sluga
- **WHEN** użytkownik zmienia slug z `stara-pasieka` na `nowa-pasieka` i potwierdza ostrzeżenie
- **THEN** powstaje dokument `publicProfiles/nowa-pasieka`, a dokument `publicProfiles/stara-pasieka` zostaje usunięty
- **AND** adres `/stara-pasieka` przestaje wyświetlać profil bez przekierowania

---

### Requirement: Routing publiczny i rozpoznawanie ścieżek
Aplikacja SHALL obsługiwać trasy publiczne oparte na ścieżce: `/{slug}` dla publicznego profilu oraz `/nasze-pasieki` dla katalogu. Router SHALL odczytać `window.location.pathname` przy starcie aplikacji i SHALL reagować na zdarzenie `popstate`. Istniejące trasy hash SHALL pozostać bez zmian i SHALL NOT być interpretowane jako slug. Znane ścieżki aplikacji oraz slugi zarezerwowane SHALL NOT być traktowane jako publiczny profil.

#### Scenario: Wejście bezpośrednio na profil
- **WHEN** niezalogowany odwiedzający otwiera adres `https://<host>/pasieka-lisiecka-2026`
- **THEN** aplikacja odczytuje slug z `pathname` i wyświetla publiczny profil bez wymagania logowania

#### Scenario: Wejście na katalog
- **WHEN** odwiedzający otwiera adres `/nasze-pasieki`
- **THEN** aplikacja wyświetla publiczny katalog profili, a nie próbę odczytu profilu o slug `nasze-pasieki`

#### Scenario: Nawigacja wstecz/dalej w przeglądarce
- **WHEN** odwiedzający przechodzi między `/nasze-pasieki` a `/{slug}` przyciskami wstecz/dalej przeglądarki
- **THEN** router reaguje na `popstate` i wyświetla właściwy widok bez pełnego przeładowania strony

#### Scenario: Nieistniejący slug
- **WHEN** odwiedzający otwiera `/{slug}`, dla którego nie istnieje opublikowany profil
- **THEN** aplikacja wyświetla przyjazny ekran „Nie znaleziono profilu” z linkiem do katalogu `/nasze-pasieki`
- **AND** nie ujawnia informacji, czy profil istnieje jako nieopublikowany

#### Scenario: Zachowanie tras hash
- **WHEN** użytkownik otwiera istniejący deep-link `#hive/{apiaryId}/{hiveId}` lub `#breeding-frame/{id}`
- **THEN** aplikacja obsługuje go dotychczasowym mechanizmem hash bez zmiany zachowania

---

### Requirement: Publikacja i cofnięcie publikacji profilu
Profil SHALL być domyślnie nieopublikowany. Publikacja SHALL wymagać ustawienia `published = true` przez właściciela oraz SHALL wymagać niepustego `displayName` i poprawnego sluga. Cofnięcie publikacji SHALL natychmiast ukryć profil w katalogu i pod adresem `/{slug}`. Aplikacja SHALL udostępniać podgląd profilu przed publikacją.

#### Scenario: Publikacja kompletnego profilu
- **WHEN** właściciel uzupełni nazwę i poprawny slug, a następnie zaznaczy „Opublikuj mój profil”
- **THEN** dokument otrzymuje `published = true` i aktualny `updatedAt`
- **AND** profil staje się widoczny pod `/{slug}` oraz w katalogu `/nasze-pasieki`

#### Scenario: Blokada publikacji bez wymaganych danych
- **WHEN** właściciel próbuje opublikować profil bez nazwy lub z niepoprawnym slugiem
- **THEN** aplikacja blokuje publikację i wskazuje brakujące lub błędne pole

#### Scenario: Cofnięcie publikacji
- **WHEN** właściciel odznacza „Opublikuj mój profil”
- **THEN** `published` zmienia się na `false`
- **AND** profil natychmiast znika z katalogu i przestaje być dostępny pod `/{slug}`

#### Scenario: Podgląd przed publikacją
- **WHEN** właściciel wybiera podgląd nieopublikowanego profilu
- **THEN** aplikacja pokazuje widok profilu w trybie podglądu dostępnym wyłącznie dla właściciela

---

### Requirement: Renderowanie i sanityzacja treści Markdown
Aplikacja SHALL renderować `descriptionMarkdown` po stronie klienta z whitelistowanego podzbioru Markdown obejmującego nagłówki, akapity, pogrubienie, kursywę, listy, cytaty, kod inline i linki. Surowy HTML SHALL NOT być wykonywany. Renderer SHALL sanityzować wynik i SHALL dodawać do linków `rel="noopener noreferrer"` oraz `target="_blank"`. Nieobsługiwana składnia SHALL być prezentowana jako tekst, a nie jako aktywny HTML.

#### Scenario: Renderowanie dozwolonego Markdown
- **WHEN** profil zawiera nagłówek, akapit, listę i link w Markdown
- **THEN** odwiedzający widzi sformatowaną treść, a link jest klikalny i otwiera się w nowej karcie z `rel="noopener noreferrer"`

#### Scenario: Próba wstrzyknięcia HTML lub skryptu
- **WHEN** treść profilu zawiera tag `<script>`, atrybut `onerror` lub inny surowy HTML
- **THEN** renderer usuwa lub neutralizuje niebezpieczną treść
- **AND** skrypt nie zostaje wykonany w przeglądarce odwiedzającego

#### Scenario: Nieobsługiwana składnia
- **WHEN** treść zawiera konstrukcję spoza whitelisty (np. osadzony iframe)
- **THEN** konstrukcja jest wyświetlana jako tekst lub usuwana, bez osadzania zewnętrznej treści

---

### Requirement: Przetwarzanie i limit zdjęcia profilowego
Zdjęcie profilowe SHALL być przetwarzane po stronie klienta przed zapisem: skalowane do maksymalnie 1200 px dłuższego boku i kompresowane do JPEG lub WebP z jakością około 0,8. Wynik SHALL być zapisany jako data URL w polu `photoDataUrl`. Aplikacja SHALL odrzucać zdjęcie, którego wynik przekracza około 400 KB, z czytelnym komunikatem. Aplikacja SHALL NOT używać Cloud Storage do przechowywania zdjęcia.

#### Scenario: Dodanie zdjęcia w limicie rozmiaru
- **WHEN** użytkownik wybiera zdjęcie, którego skompresowany wynik nie przekracza 400 KB
- **THEN** aplikacja zapisuje data URL w `photoDataUrl` i pokazuje podgląd zdjęcia

#### Scenario: Odrzucenie zbyt dużego zdjęcia
- **WHEN** skompresowany wynik przekracza 400 KB
- **THEN** aplikacja nie zapisuje zdjęcia i wyświetla komunikat o maksymalnym rozmiarze oraz propozycję wybrania mniejszego pliku

#### Scenario: Usunięcie zdjęcia
- **WHEN** użytkownik usuwa zdjęcie z profilu
- **THEN** pole `photoDataUrl` zostaje usunięte lub puste, a profil nadal działa bez zdjęcia

#### Scenario: Brak Cloud Storage
- **WHEN** użytkownik dodaje zdjęcie
- **THEN** żaden plik nie jest wysyłany do Cloud Storage
- **AND** całość odbywa się w przeglądarce i w dokumencie Firestore

---

### Requirement: Katalog „Nasze pasieki” — lista profili
Aplikacja SHALL udostępniać publiczny katalog pod `/nasze-pasieki` bez logowania. Katalog SHALL pobierać wyłącznie profile z `published == true`, SHALL sortować je po `updatedAt` malejąco i SHALL ograniczać zapytanie do maksymalnie 100 profili. Każda pozycja SHALL prezentować nazwę, zdjęcie (jeśli istnieje), opis w skrócie, adres tekstowy oraz link do `/{slug}`. Katalog SHALL wyświetlać stan pusty, gdy nie ma opublikowanych profili. Nad listą SHALL być mapa pasiek (`apiary-map-from-address`).

#### Scenario: Lista opublikowanych profili
- **WHEN** odwiedzający otwiera `/nasze-pasieki` i istnieją opublikowane profile
- **THEN** widzi listę profili posortowaną od najnowszej aktualizacji
- **AND** każda pozycja linkuje do właściwego `/{slug}`

#### Scenario: Pominięcie profili nieopublikowanych
- **WHEN** w bazie istnieją profile z `published == false`
- **THEN** nie pojawiają się one na liście katalogu ani w wyniku zapytania

#### Scenario: Limit i brak pełnego skanowania
- **WHEN** liczba opublikowanych profili przekracza 100
- **THEN** katalog pobiera maksymalnie 100 profili i nie wykonuje pełnego skanowania kolekcji
- **AND** interfejs informuje, że wyświetlana jest pierwsza setka profili, a zwiększenie limitu wymaga zmiany konfiguracji

#### Scenario: Pusty katalog
- **WHEN** nie ma żadnego opublikowanego profilu
- **THEN** katalog wyświetla przyjazny stan pusty z informacją, że można tu wrócić później

#### Scenario: Mapa nad listą profili
- **WHEN** katalog wyświetla opublikowane profile
- **THEN** nad listą widoczna jest mapa pasiek z markerami dla geokodowanych adresów
- **AND** profile bez możliwej lokalizacji pozostają na liście bez markera

---

### Requirement: Publiczny odczyt profilu
Reguły Cloud Firestore SHALL zezwalać na publiczny odczyt dokumentu profilu wyłącznie gdy `published == true`.

#### Scenario: Publiczny odczyt opublikowanego profilu
- **WHEN** niezalogowany klient odczytuje `publicProfiles/{slug}` z `published == true`
- **THEN** reguły zezwalają na odczyt

#### Scenario: Odmowa odczytu nieopublikowanego profilu
- **WHEN** niezalogowany klient próbuje odczytać `publicProfiles/{slug}` z `published == false`
- **THEN** reguły odmawiają dostępu

#### Scenario: Zapis przez właściciela
- **WHEN** zalogowany użytkownik, którego prywatny wskaźnik `users/{uid}.publicProfileSlug` wskazuje slug, aktualizuje profil
- **THEN** reguły zezwalają na zapis, jeśli `users/{uid}.publicProfileSlug` wskazuje ten profil

---

### Requirement: Dostęp właściciela do profilu
Właściciel SHALL mieć prawo odczytu i zapisu profilu, gdy prywatny dokument `users/{uid}.publicProfileSlug` wskazuje jego slug.

#### Scenario: Dostęp właściciela do szkicu
- **WHEN** właściciel odczytuje lub aktualizuje własny nieopublikowany profil
- **THEN** reguły zezwalają na operację

#### Scenario: Odmowa dostępu osobie postronnej
- **WHEN** inny zalogowany użytkownik próbuje odczytać lub zapisać profil
- **THEN** reguły odmawiają operacji

---

### Requirement: Prywatne mapowanie i atomowe przypisanie profilu
Publiczny dokument SHALL NOT zawierać `ownerUid`. Prywatny wskaźnik `users/{uid}.publicProfileSlug` SHALL być zmieniany atomowo z dokumentem profilu.

#### Scenario: Utworzenie profilu przez właściciela
- **WHEN** zalogowany użytkownik tworzy profil i ustawia wskaźnik w tej samej atomowej operacji
- **THEN** reguły zezwalają na utworzenie

#### Scenario: Próba przejęcia cudzego profilu
- **WHEN** użytkownik zapisuje profil bez zgodnego prywatnego wskaźnika
- **THEN** reguły odmawiają operacji

---

### Requirement: Zwijana sekcja profilu publicznego w Ustawieniach
Ustawienia SHALL zawierać piątą sekcję „Publiczny profil pszczelarza”, dostępną wyłącznie dla zalogowanego użytkownika i pozwalającą zarządzać wyłącznie jego własnym profilem. Sekcja SHALL być niezależnie zwijana i domyślnie zwinięta (jak wszystkie sekcje Ustawień), SHALL być renderowana przed sekcją Ogólne i SHALL NIE zawierać pól adresu e-mail, szerokości geograficznej ani długości geograficznej. Sekcja SHALL walidować pola inline i SHALL zawierać krótkie wyjaśnienie sluga.

#### Scenario: Pola formularza profilu
- **WHEN** właściciel otwiera sekcję profilu publicznego
- **THEN** widzi pola slug, nazwa wyświetlana, opis Markdown, zdjęcie, adres tekstowy, opcjonalny telefon, checkbox publikacji, podgląd i przycisk kopiowania publicznego linku
- **AND** interfejs informuje, że telefon jest opcjonalny i publiczny
- **AND** formularz nie zawiera pól szerokości i długości geograficznej

#### Scenario: Zwijanie i rozwijanie sekcji
- **WHEN** właściciel klika nagłówek sekcji profilu publicznego
- **THEN** treść sekcji ukrywa się lub pokazuje niezależnie od pozostałych sekcji Ustawień
- **AND** nagłówek ma `aria-expanded="true"` przy rozwiniętej sekcji i `"false"` przy zwiniętej

#### Scenario: Domyślnie zwinięta sekcja
- **WHEN** właściciel otwiera Ustawienia
- **THEN** sekcja profilu publicznego jest zwinięta (nagłówek z `aria-expanded="false"`, treść ukryta) przed sekcją Ogólne
- **AND** pozostałe sekcje Ustawień również są domyślnie zwinięte

#### Scenario: Wyjaśnienie sluga
- **WHEN** właściciel widzi pole slug
- **THEN** pod polem wyświetla się krótki tekst wyjaśniający, że slug to końcowa część publicznego adresu, np. `pasieka-lisiecka` w `https://<host>/pasieka-lisiecka`
- **AND** tekst informuje o dozwolonych małych literach, cyfrach, myślnikach i długości 3–40 znaków

#### Scenario: Brak dostępu do cudzego profilu
- **WHEN** użytkownik próbuje zarządzać profilem publicznym innego użytkownika
- **THEN** aplikacja i reguły Firestore odmawiają dostępu

#### Scenario: Zapis ustawień profilu
- **WHEN** właściciel uzupełnia pola i zapisuje zmiany
- **THEN** aplikacja waliduje slug, nazwę, długość opisu i telefon, a następnie zapisuje poprawne dane
- **AND** po zapisie aktualizuje `updatedAt`
- **AND** dokument nie zawiera współrzędnych geograficznych

#### Scenario: Brak pola e-mail
- **WHEN** właściciel konfiguruje profil publiczny
- **THEN** formularz nie zawiera pola adresu e-mail i nie zapisuje go w dokumencie profilu

#### Scenario: Kopiowanie linku publicznego
- **WHEN** właściciel wybiera „Kopiuj link”
- **THEN** aplikacja kopiuje pełny adres `https://<host>/{slug}` do schowka i potwierdza operację

#### Scenario: Ostrzeżenie o zmianie sluga
- **WHEN** właściciel zmienia slug na inny
- **THEN** aplikacja wyświetla ostrzeżenie, że stary link i tag NFC przestaną działać
- **AND** zapisuje zmianę dopiero po potwierdzeniu

---

### Requirement: Spójność językowa, motywu i dostępności
Publiczny profil i katalog SHALL być dostępne w językach polskim i angielskim zgodnie z wybranym językiem aplikacji lub językiem przeglądarki dla osób niezalogowanych. Widoki SHALL obsługiwać tryb jasny i ciemny (`dark:`) oraz SHALL zapewniać czytelne stany ładowania, błędów i pustych wyników. Interaktywne elementy SHALL mieć odpowiednio duże cele dotykowe i etykiety dostępne dla czytników ekranu.

#### Scenario: Przełączenie języka
- **WHEN** odwiedzający ma ustawiony język angielski
- **THEN** publiczny profil i katalog wyświetlają etykiety, komunikaty błędów i stany puste w języku angielskim

#### Scenario: Tryb ciemny
- **WHEN** użytkownik ma włączony tryb ciemny
- **THEN** publiczny profil i katalog używają stylów `dark:` bez elementów o nieczytelnym kontraście

#### Scenario: Stan ładowania i błędu
- **WHEN** dane profilu lub katalogu są w trakcie pobierania albo wystąpi błąd sieci
- **THEN** użytkownik widzi odpowiednio stan ładowania lub komunikat błędu z możliwością ponowienia

---

### Requirement: Usuwanie konta i profilu publicznego
Usunięcie konta użytkownika SHALL usuwać także jego publiczny profil wskazany w prywatnym `users/{uid}.publicProfileSlug`. Do czasu wdrożenia pełnego przepływu usuwania konta użytkownik SHALL mieć możliwość ręcznego usunięcia lub cofnięcia publikacji profilu w Ustawieniach. Operacja usunięcia profilu SHALL być bezpieczna dla pozostałych danych użytkownika i SHALL NOT usuwać pasieczysk ani uli.

#### Scenario: Usunięcie konta usuwa profil
- **WHEN** użytkownik usuwa konto, a ma profil publiczny
- **THEN** dokument `publicProfiles/{slug}` zostaje usunięty
- **AND** adres `/{slug}` przestaje być dostępny

#### Scenario: Ręczne usunięcie profilu
- **WHEN** właściciel wybiera usunięcie profilu publicznego w Ustawieniach
- **THEN** dokument profilu zostaje usunięty, a pasieczyska, ule i inne dane pozostają nietknięte

#### Scenario: Cofnięcie publikacji zamiast usunięcia
- **WHEN** właściciel chce tymczasowo ukryć profil
- **THEN** może odznaczyć publikację bez usuwania danych profilu

---

### Requirement: Testy i weryfikacja zmiany
Zmiana SHALL być weryfikowana testami jednostkowymi walidacji sluga i sanityzacji Markdown, testami reguł Firestore oraz testami E2E publicznego profilu, katalogu, zwijanej sekcji ustawień i cofnięcia publikacji. Testy SHALL być uruchamiane przez cele `make`, a nie przez bezpośrednie wywołanie runnerów.

#### Scenario: Testy walidacji sluga
- **WHEN** uruchamiane są testy jednostkowe
- **THEN** pokrywają poprawne slugi, niepoprawne znaki, długość, slugi zarezerwowane i kolizje

#### Scenario: Testy reguł Firestore
- **WHEN** uruchamiane są testy reguł
- **THEN** weryfikują publiczny odczyt opublikowanego profilu, odmowę dla nieopublikowanego oraz zapis właściciela i odmowę dla obcego użytkownika

#### Scenario: Test E2E publicznego widoku
- **WHEN** uruchamiany jest test E2E
- **THEN** obejmuje wejście na `/{slug}`, wejście na `/nasze-pasieki`, zwijanie sekcji profilu publicznego, widoczność wyjaśnienia sluga oraz zniknięcie profilu po cofnięciu publikacji
- **AND** nie sprawdza mapy ani markerów, ponieważ katalog ich nie zawiera