# zbiorcze-wlaczanie-polawiania-pylku-pasieki-towarowej Specification

## Purpose
Dodaje w ustawieniach pasieki towarowej (modal edycji pasieczyska) zbiorcze sterowanie poławiaczem pyłku: selektor **„Poławiacz pyłku dla całej pasieki”** i przycisk **„Zastosuj do wszystkich uli”** z potwierdzeniem. Operacja ustawia typ poławiacza we wszystkich ulach pasieki (także poza wczytaną stroną paginacji), włącza lub wyłącza poławianie na poziomie pasieki oraz odświeża karty uli, alerty i widok „Do zrobienia” bez otwierania każdego ula osobno. Dane historyczne pobrań pyłku pozostają nienaruszone.

## ADDED Requirements

### Requirement: Sekcja zbiorczego poławiacza w ustawieniach pasieki towarowej
Modal edycji pasieki towarowej (`apiaryType /= "trutowisko"`) SHALL zawierać selektor **„Poławiacz pyłku dla całej pasieki”** (`data-testid="apiary-bulk-pollen-trap-select"`) i przycisk **„Zastosuj do wszystkich uli”** (`data-testid="apiary-bulk-pollen-trap-apply"`). Sekcja SHALL NOT występować w modalu tworzenia pasieki ani w trutowisku. Przycisk SHALL być nieaktywny przy pustym wyborze lub `hiveCount = 0`.

#### Scenario: Otwarcie ustawień pasieki towarowej
- **WHEN** użytkownik otworzy modal edycji pasieki towarowej z co najmniej jednym ulem
- **THEN** widoczna jest sekcja „Poławiacz pyłku dla całej pasieki” z pustym wyborem „Wybierz…”
- **AND** przycisk „Zastosuj do wszystkich uli” jest nieaktywny do czasu wybrania typu

#### Scenario: Wybór typu aktywuje przycisk
- **WHEN** użytkownik wybierze „Dennicowy” albo „Powałkowy” w selektorze zbiorczym
- **THEN** przycisk „Zastosuj do wszystkich uli” staje się aktywny

#### Scenario: Pusta pasieka blokuje operację
- **WHEN** użytkownik otworzy ustawienia pasieki towarowej bez uli (`hiveCount = 0`)
- **THEN** przycisk „Zastosuj do wszystkich uli” jest nieaktywny
- **AND** wyświetlany jest komunikat, że pasieka nie ma jeszcze uli

#### Scenario: Brak sekcji zbiorczej przy tworzeniu pasieki i w trutowisku
- **WHEN** użytkownik tworzy nową pasiekę albo otwiera ustawienia pasieki typu `trutowisko`
- **THEN** selektor zbiorczego poławiacza i przycisk „Zastosuj do wszystkich uli” nie są wyświetlane

### Requirement: Potwierdzenie zbiorczego zastosowania z liczbą uli
Kliknięcie „Zastosuj do wszystkich uli” SHALL otwierać dialog potwierdzenia (`role="dialog"`, `data-testid="apiary-bulk-pollen-trap-confirm-dialog"`) z nazwą pasieki, wybranym poławiaczem i liczbą uli z `hiveCount`. Dialog SHALL mieć przycisk „Anuluj” i przycisk potwierdzający („Zastosuj”, a dla „Brak” — „Wyłącz poławiacz”). Anulowanie i Escape SHALL NOT zapisywać zmian i SHALL przywracać fokus do przycisku otwierającego.

#### Scenario: Dialog pokazuje typ i liczbę uli
- **GIVEN** pasieka towarowa ma 12 uli, a użytkownik wybrał poławiacz „Dennicowy”
- **WHEN** użytkownik kliknie „Zastosuj do wszystkich uli”
- **THEN** dialog potwierdzenia pokazuje nazwę pasieki, poławiacz „Dennicowy” i liczbę `12` uli
- **AND** nie następuje jeszcze żaden zapis

#### Scenario: Anulowanie nie zmienia danych
- **WHEN** użytkownik otworzy dialog potwierdzenia i kliknie „Anuluj” albo naciśnie Escape
- **THEN** dialog zamyka się bez zapisu
- **AND** poławiacze uli i `pollenTrappingEnabled` pasieki pozostają bez zmian

#### Scenario: Etykieta wyłączenia dla opcji „Brak”
- **WHEN** użytkownik wybierze „Brak (wyłącz na całej pasiece)” i otworzy dialog potwierdzenia
- **THEN** przycisk potwierdzający ma etykietę „Wyłącz poławiacz”
- **AND** treść dialogu informuje, że poławiacz zostanie usunięty ze wszystkich uli pasieki

### Requirement: Zastosowanie typu poławiacza do wszystkich uli pasieki
Po potwierdzeniu typu `powałkowy` albo `dennicowy` system SHALL ustawić `pollenTrap` na ten typ we wszystkich ulach pasieki (także poza wczytaną stroną paginacji). Ulom bez poławiacza lub z innym typem SHALL ustawić `pollenTrapSince` na bieżącą datę i wyczyścić `lastPollenCollectionDate`; ulom z tym samym typem SHALL zachować oba pola. Operacja SHALL ustawić `pollenTrappingEnabled = true`, nie ruszając notatek ani pozostałych pól uli.

#### Scenario: Zastosowanie poławiacza dennicowego do całej pasieki
- **GIVEN** pasieka ma trzy ule: jeden bez poławiacza, jeden z poławiaczem powałkowym i jeden z poławiaczem dennicowym
- **WHEN** użytkownik zastosuje poławiacz „Dennicowy” do wszystkich uli i potwierdzi
- **THEN** wszystkie trzy ule mają `pollenTrap = "dennicowy"`
- **AND** ul bez poławiacza i ul powałkowy mają `pollenTrapSince` ustawione na bieżącą datę oraz puste `lastPollenCollectionDate`
- **AND** ul dennicowy zachowuje dotychczasowe `pollenTrapSince` i `lastPollenCollectionDate`
- **AND** dokument pasieki ma `pollenTrappingEnabled = true`

#### Scenario: Ule spoza wczytanej strony paginacji też są aktualizowane
- **GIVEN** pasieka ma więcej uli, niż mieści się na aktualnie wczytanej stronie listy
- **WHEN** użytkownik zastosuje typ poławiacza do wszystkich uli i potwierdzi
- **THEN** zapis obejmuje wszystkie ule pasieki, również te jeszcze niewyświetlone
- **AND** po ponownym wczytaniu listy wszystkie ule mają wybrany typ poławiacza

#### Scenario: Notatki i historia pobrań pozostają bez zmian
- **GIVEN** ule pasieki mają zapisane notatki pobrań pyłku
- **WHEN** użytkownik zastosuje nowy typ poławiacza do wszystkich uli
- **THEN** notatki pobrań, ich tag `pylek` i historia zbiorów pozostają nienaruszone
- **AND** zmieniają się wyłącznie pola poławiacza wymienione w wymaganiu

### Requirement: Wyłączenie poławiacza na całej pasiece
Po potwierdzeniu opcji „Brak” system SHALL ustawić `pollenTrap = "brak"`, `pollenTrapSince = ""` i `lastPollenCollectionDate = ""` we wszystkich ulach pasieki oraz `pollenTrappingEnabled = false` na dokumencie pasieki. Notatki pobrań, tag `pylek`, interwały opróżniania i pozostałe dane SHALL pozostać bez zmian. Po wyłączeniu powierzchnie poławiania SHALL być ukryte zgodnie z `wlaczanie-polawiania-pylku-pasieki-towarowej`, a alerty `(!)` i wpisy To-Do poławiacza SHALL przestać być wyświetlane.

#### Scenario: Wyłączenie poławiacza we wszystkich ulach
- **GIVEN** pasieka ma włączone poławianie, a jej ule mają poławiacze dennicowe i powałkowe
- **WHEN** użytkownik wybierze „Brak”, potwierdzi „Wyłącz poławiacz” i operacja się powiedzie
- **THEN** wszystkie ule mają `pollenTrap = "brak"`, puste `pollenTrapSince` i puste `lastPollenCollectionDate`
- **AND** dokument pasieki ma `pollenTrappingEnabled = false`
- **AND** w widoku pasieki, karcie ula i „Do zrobienia” nie ma powierzchni ani alertów poławiacza

#### Scenario: Wyłączenie nie kasuje historii
- **GIVEN** pasieka ma zapisane notatki pobrań pyłku i interwały `3`/`5` dni
- **WHEN** użytkownik wyłączy poławiacz na całej pasiece
- **THEN** notatki pobrań, tag `pylek` i interwały `3`/`5` pozostają zapisane
- **AND** po ponownym włączeniu poławiania historia jest dostępna w zakładce „Poławianie pyłku” i na wykresie

### Requirement: Natychmiastowa spójność interfejsu po zbiorczym zastosowaniu
Po udanym zastosowaniu interfejs SHALL odzwierciedlić nowy stan bez przeładowania: checkbox „Włącz poławianie pyłku” w otwartym modalu SHALL przyjąć `true` dla typu i `false` dla „Brak”, karty uli SHALL pokazać nowy poławiacz, a alerty `(!)` i widok „Do zrobienia” SHALL się przeliczyć. Operacja SHALL dotyczyć wyłącznie uli wybranej pasieki; ponowne otwarcie modala SHALL pokazać stan zapisany w Firestore.

#### Scenario: Modal i lista uli aktualizują się od razu
- **WHEN** użytkownik zastosuje poławiacz „Powałkowy” do wszystkich uli i potwierdzi
- **THEN** checkbox „Włącz poławianie pyłku” w otwartym modalu jest zaznaczony
- **AND** karty uli pokazują poławiacz powałkowy bez odświeżania strony
- **AND** widok „Do zrobienia” przelicza reguły poławiacza dla tej pasieki

#### Scenario: Późniejszy zapis modala nie cofa bramki
- **GIVEN** użytkownik zastosował typ poławiacza do wszystkich uli w otwartym modalu edycji
- **WHEN** użytkownik zamknie modal przyciskiem „Zapisz” bez zmiany checkboxa
- **THEN** dokument pasieki nadal ma `pollenTrappingEnabled = true`
- **AND** ustawienia poławiaczy uli pozostają zapisane

#### Scenario: Operacja nie dotyka innych pasiek
- **GIVEN** użytkownik ma dwie pasieki towarowe z ulami
- **WHEN** zastosuje poławiacz do wszystkich uli jednej pasieki
- **THEN** ule drugiej pasieki i jej `pollenTrappingEnabled` pozostają bez zmian

### Requirement: Obsługa błędu zapisu zbiorczego
Jeżeli zbiorczy zapis do Firestore nie powiedzie się, aplikacja SHALL wyświetlić komunikat błędu przez dotychczasowy kanał błędów operacji i SHALL NOT potwierdzać sukcesu. Po ponownym wczytaniu danych obowiązuje stan zapisany w Firestore; częściowy zapis SHALL być raportowany jako błąd, a użytkownik SHALL móc ponowić operację.

#### Scenario: Błąd zapisu pokazuje komunikat
- **GIVEN** zapis do Firestore kończy się błędem
- **WHEN** użytkownik potwierdzi zbiorcze zastosowanie poławiacza
- **THEN** wyświetlany jest komunikat błędu
- **AND** aplikacja nie informuje o sukcesie operacji
- **AND** użytkownik może ponowić operację po usunięciu przyczyny błędu

### Requirement: Dostępność, języki i tryb ciemny
Wszystkie nowe etykiety, opcje selektora, przyciski, komunikaty i dialog potwierdzenia SHALL być przetłumaczone na język polski i angielski, SHALL wspierać tryb jasny i ciemny (`dark:`) oraz nawigację z klawiatury z czytelnym fokusem i obszarem aktywacji co najmniej 44 px. Dialog SHALL mieć `role="dialog"`, tytuł, początkowe skupienie, zamykanie Escape i powrót fokusu do przycisku otwierającego. Na wąskim ekranie sekcja i dialog SHALL pozostawać w całości widoczne i przewijalne.

#### Scenario: Przełączanie języka i trybu ciemnego
- **WHEN** użytkownik przełączy język na angielski i włączy tryb ciemny
- **THEN** etykiety selektora, przycisków i dialogu są angielskie i czytelne w trybie ciemnym

#### Scenario: Obsługa klawiatury i Escape
- **WHEN** użytkownik porusza się klawiaturą po sekcji zbiorczego poławiacza i dialogu potwierdzenia
- **THEN** wszystkie kontrolki są osiągalne, fokus jest widoczny, a Escape zamyka dialog bez zapisu i przywraca fokus do przycisku „Zastosuj do wszystkich uli”
