# wlaczanie-polawiania-pylku-pasieki-towarowej Specification

## Purpose
Dodaje przełącznik per pasieka towarowa **„Włącz poławianie pyłku”** w ustawieniach (modal edycji) pasieki. Przy odznaczonym przełączniku cała funkcjonalność poławiania pyłku ze specyfikacji `polawianie-pylku-ule-towarowe` jest ukryta dla tej pasieki: pola interwałów w modalu edycji, podwidok pasieki z wykresem zbiorów, zakładka „Poławianie pyłku” i szybka akcja w karcie ula, selektor poławiacza, alert opróżniania poławiacza oraz reguła To-Do. Zapisane dane poławiania pozostają nienaruszone i wracają po ponownym włączeniu; tag notatek `pylek` pozostaje dostępny niezależnie od przełącznika.

## ADDED Requirements

### Requirement: Przełącznik „Włącz poławianie pyłku” w ustawieniach pasieki towarowej
Dokument pasieki SHALL zawierać pole `pollenTrappingEnabled : Bool`, a modal edycji pasieki towarowej (`apiaryType /= "trutowisko"`) SHALL zawierać checkbox **„Włącz poławianie pyłku”** (EN: **„Enable pollen trapping”**, `data-testid="apiary-pollen-trapping-toggle"`), którego zapis utrwala wartość pola na dokumencie pasieki. Brak pola SHALL dekodować się do `false` bez migracji danych. Modal tworzenia pasieki ani trutowiska SHALL NOT pokazywać tego przełącznika.

#### Scenario: Brak zapisanej wartości oznacza wyłączone poławianie
- **WHEN** użytkownik otworzy ustawienia pasieki towarowej, której dokument nie zawiera pola `pollenTrappingEnabled`
- **THEN** przełącznik „Włącz poławianie pyłku” jest odznaczony
- **AND** funkcjonalność poławiania pyłku tej pasieki jest ukryta

#### Scenario: Zaznaczenie i zapis przełącznika włącza poławianie dla pasieki
- **WHEN** użytkownik zaznaczy „Włącz poławianie pyłku” w ustawieniach pasieki towarowej i zapisze formularz
- **THEN** na dokumencie pasieki zapisywane jest `pollenTrappingEnabled = true`
- **AND** po ponownym otwarciu ustawień przełącznik jest zaznaczony

#### Scenario: Przełącznik nie występuje przy tworzeniu pasieki ani w trutowisku
- **WHEN** użytkownik tworzy nową pasiekę albo otwiera ustawienia pasieki typu `trutowisko`
- **THEN** przełącznik „Włącz poławianie pyłku” nie jest wyświetlany
- **AND** nowo utworzona pasieka towarowa ma poławianie wyłączone

### Requirement: Pola interwałów poławiacza widoczne tylko przy włączonym poławianiu
W modalu edycji pasieki towarowej pola interwałów opróżniania poławiacza dennicowego i powałkowego (ze specyfikacji `polawianie-pylku-ule-towarowe`) SHALL być renderowane wyłącznie, gdy przełącznik „Włącz poławianie pyłku” jest zaznaczony w bieżącym szkicu formularza. Zapis formularza przy odznaczonym przełączniku SHALL zachowywać wcześniej zapisane wartości interwałów. Walidacja interwałów (`>= 1` dzień) SHALL obowiązywać tylko przy zaznaczonym przełączniku.

#### Scenario: Odznaczenie przełącznika chowa pola interwałów
- **WHEN** użytkownik odznaczy „Włącz poławianie pyłku” w modalu edycji pasieki
- **THEN** pola interwałów poławiacza dennicowego i powałkowego znikają z formularza jeszcze przed zapisem
- **AND** zapis formularza nie blokuje się na walidacji ukrytych interwałów

#### Scenario: Ponowne włączenie pokazuje zapisane interwały
- **GIVEN** pasieka ma zapisane interwały: dennicowy `3`, powałkowy `5`, a poławianie było wyłączone i zapisane
- **WHEN** użytkownik zaznaczy przełącznik w ustawieniach pasieki
- **THEN** pola interwałów stają się widoczne z wartościami `3` i `5`
- **WHEN** użytkownik ustawi interwał mniejszy niż `1` i zapisze formularz
- **THEN** zapis jest blokowany komunikatem błędu walidacji

### Requirement: Ukrycie funkcjonalności poławiania pyłku przy wyłączonym przełączniku pasieki
Gdy pasieka towarowa ma `pollenTrappingEnabled = false` albo pole nie występuje, SHALL NOT być renderowane powierzchnie poławiania pyłku: przycisk podwidoku pasieki z wykresem, zakładka `PollenTab`, szybka akcja „Pobrano pyłek”, selektor poławiacza, alert `(!)` oraz wpis To-Do. Aplikacja SHALL NOT ładować zbiorów pyłku takiej pasieki, a bieżący podwidok/zakładka pyłku SHALL wracać do „Ule” / „Stan ula i notatki”. Warunki per-ul (`pollenTrap /= "brak"`) pozostają w mocy łącznie z bramką pasieki.

#### Scenario: Wyłączona pasieka ukrywa wszystkie powierzchnie poławiania
- **GIVEN** pasieka towarowa ma wyłączone poławianie, a jej ul ma poławiacz dennicowy z zaległym opróżnieniem
- **WHEN** użytkownik otworzy widok pasieki, kartę tego ula oraz widok „Do zrobienia”
- **THEN** nie ma podwidoku „Poławianie pyłku” ani wykresu zbiorów, zakładki „Poławianie pyłku”, szybkiej akcji „Pobrano pyłek” ani selektora poławiacza
- **AND** przy ulu nie ma alertu opróżnienia poławiacza i w „Do zrobienia” nie ma wpisu poławiacza
- **AND** aplikacja nie pobiera notatek zbiorów pyłku tej pasieki

#### Scenario: Powrót z wyłączonego poławiania nie zostawia pustego widoku
- **GIVEN** użytkownik ma otwartą zakładkę „Poławianie pyłku” ula albo podwidok „Poławianie pyłku” pasieki, a poławianie zostaje wyłączone (np. po zapisie ustawień pasieki)
- **WHEN** użytkownik wróci do karty ula albo widoku pasieki
- **THEN** renderowana jest zakładka „Stan ula i notatki” / podwidok „Ule”
- **AND** żaden pusty ekran ani błąd nie jest wyświetlany

#### Scenario: Włączenie przywraca powierzchnie poławiania
- **GIVEN** pasieka ma włączony przełącznik, a ul ma poławiacz dennicowy
- **WHEN** użytkownik otworzy widok pasieki i kartę ula
- **THEN** widoczny jest podwidok „Poławianie pyłku”, zakładka „Poławianie pyłku”, szybka akcja „Pobrano pyłek” i selektor poławiacza
- **AND** obowiązują dotychczasowe warunki ze specyfikacji `polawianie-pylku-ule-towarowe` (np. brak szybkiej akcji przy `pollenTrap = "brak"`)

### Requirement: Zachowanie danych poławiania i taga `pylek` przy wyłączonym przełączniku
Wyłączenie przełącznika SHALL NOT usuwać ani resetować danych poławiania: notatek pobrań pyłku, pól ula `pollenTrap`, `pollenTrapSince`, `lastPollenCollectionDate` ani interwałów pasieki. Tag `pylek` SHALL pozostawać dostępny w selektorze tagów i filtrze listy notatek, a notatki poławiania SHALL nadal występować w głównej liście „Notatki” ula. Po ponownym włączeniu AND historia pobrań jest widoczna w zakładce „Poławianie pyłku” i na wykresie zbiorów.

#### Scenario: Wyłączenie i ponowne włączenie przywraca historię pobrań
- **GIVEN** pasieka ma zapisane pobrania pyłku uli oraz interwały `3`/`5` dni
- **WHEN** użytkownik wyłączy i zapisze przełącznik, a następnie włączy go ponownie
- **THEN** zakładka „Poławianie pyłku” i wykres zbiorów pokazują dotychczasowe pobrania
- **AND** interwały pozostają `3` i `5`

#### Scenario: Tag „Pyłek” działa niezależnie od przełącznika
- **GIVEN** pasieka ma wyłączone poławianie
- **WHEN** użytkownik doda tag „Pyłek” do zwykłej notatki ula i wybierze go w filtrze listy notatek
- **THEN** notatka wyświetla chip „Pyłek”, a lista pokazuje wyłącznie pasujące notatki
- **AND** historyczne notatki pobrań pyłku nadal występują w głównej liście „Notatki”

### Requirement: Dostępność, języki i tryb ciemny przełącznika
Etykieta przełącznika „Włącz poławianie pyłku” SHALL być przetłumaczona na język polski i angielski (**„Enable pollen trapping”**), SHALL wspierać tryb jasny i ciemny (`dark:`) oraz nawigację z klawiatury z czytelnym fokusem i obszarem aktywacji co najmniej 44 px. Ukrycie pól interwałów i powierzchni poławiania SHALL NOT zmieniać wyglądu pozostałych kontrolek modala ani karty ula.

#### Scenario: Przełączanie języka i trybu ciemnego
- **WHEN** użytkownik przełączy język na angielski i włączy tryb ciemny
- **THEN** etykieta przełącznika jest angielska, a przełącznik, pola interwałów i pozostałe kontrolki modala pozostają czytelne w trybie ciemnym
- **AND** przełącznik jest osiągalny z klawiatury i ma czytelny fokus
