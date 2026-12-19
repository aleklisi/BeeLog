# Spec Delta

## MODIFIED Requirements

### Requirement: Sekcje ustawień responsywne
Każda sekcja ustawień MUST na telefonie układać się w jednej kolumnie na pełnej szerokości, a na laptopie wykorzystywać szerokość ekranu z ograniczoną szerokością czytania formularzy.

#### Scenario: Ustawienia na telefonie
- **WHEN** użytkownik otwiera ustawienia na ekranie 375px
- **THEN** pasek zakładek zawija się w kilka wierszy bez wyjścia poza ekran
- **AND** aktywna zakładka ma obszar aktywacji co najmniej 44px wysokości
- **AND** treść aktywnej zakładki zajmuje pełną szerokość bez poziomego przewijania

#### Scenario: Ustawienia na laptopie
- **WHEN** użytkownik otwiera ustawienia na ekranie 1280px
- **THEN** formularze nie są niepotrzebnie rozciągnięte na całą szerokość ekranu
- **AND** pasek zakładek mieści się w jednym wierszu

### Requirement: Przyciski usuwania zasobów wygodne w dotyku
Małe przyciski usuwania typu ramki, typu ułika i rasy („❌”) MUST mieć cel dotykowy co najmniej 44px na telefonie lub wyraźną otaczającą strefę klikalną.

#### Scenario: Usuwanie typu ramki na telefonie
- **WHEN** użytkownik dotyka przycisku usuwania typu ramki na ekranie 375px
- **THEN** typ ramki jest usuwany po potwierdzeniu
- **AND** cel dotykowy ma co najmniej 44px wysokości

### Requirement: Modal usunięcia konta na telefonie
Modal potwierdzenia usunięcia konta MUST mieścić się w wysokości i szerokości ekranu telefonu z dostępnymi przyciskami Anuluj/Usuń.

#### Scenario: Modal usunięcia konta na telefonie
- **WHEN** użytkownik otwiera modal usunięcia konta na ekranie 375px
- **THEN** modal mieści się w ekranie, pola i przyciski są dostępne, zawartość przewija się wewnątrz modala

## ADDED Requirements

### Requirement: Pasek zakładek ustawień
Widok ustawień SHALL mieć pasek zakładek z tylko jedną aktywną zakładką i renderować wyłącznie treść aktywnej zakładki. Stan aktywnej zakładki SHALL być wyłącznie stanem sesyjnym w `Model` bez zapisu do Firestore ani `localStorage`. Otwarcie lub ponowne otwarcie ustawień SHALL ustawiać aktywną zakładkę na „Profil publiczny”.

#### Scenario: Domyślna zakładka po otwarciu ustawień
- **WHEN** użytkownik otworzy widok ustawień
- **THEN** aktywna jest zakładka „Profil publiczny”
- **AND** pasek pokazuje w kolejności zakładki „Profil publiczny”, „Ogólne”, „Pasieczyska towarowe”, „Monitorowanie warrozy”, „Trutowiska”, „Hodowla matek”
- **AND** pozostałe zakładki są nieaktywne

#### Scenario: Przełączenie pokazuje tylko wybraną treść
- **WHEN** użytkownik kliknie zakładkę „Pasieczyska towarowe”
- **THEN** widoczna jest treść zakładki „Pasieczyska towarowe” (włączenie/wyłączenie, typy ramek)
- **AND** treść pozostałych zakładek nie jest renderowana

#### Scenario: Przełączenie bez zapisu
- **WHEN** użytkownik przełącza zakładki „Ogólne”, „Trutowiska” i „Hodowla matek”
- **THEN** aplikacja nie zapisuje wyboru zakładki w Firestore ani `localStorage`

#### Scenario: Reset po ponownym otwarciu
- **GIVEN** użytkownik zostawił widok ustawień z aktywną zakładką „Monitorowanie warrozy”
- **WHEN** wróci do listy pasieczysk i otworzy ustawienia ponownie
- **THEN** aktywna jest zakładka „Profil publiczny”

### Requirement: Dostępność paska zakładek ustawień
Pasek zakładek SHALL być dostępny z klawiatury, SHALL mieć widoczny fokus, `aria-selected` zgodny ze stanem aktywnej zakładki oraz obszar aktywacji co najmniej 44 px wysokości. Na wąskim ekranie pasek SHALL zawijać się bez poziomego przepełnienia. Zakładki SHALL mieć atrybut `role="tab"` i znajdować się w kontenerze z `role="tablist"`.

#### Scenario: Obsługa klawiatury i aria-selected
- **WHEN** użytkownik porusza się klawiaturą po pasku zakładek
- **THEN** aktywna zakładka ma `aria-selected="true"`, a pozostałe mają `aria-selected="false"`
- **AND** Enter lub Space aktywują skupioną zakładkę przy widocznym fokusie
- **AND** każda zakładka ma `role="tab"` w kontenerze `role="tablist"`

#### Scenario: Wąski ekran
- **WHEN** użytkownik otworzy widok na ekranie 375 px
- **THEN** przyciski zakładek zawijają się w kilka wierszy bez wyjścia poza ekran
- **AND** każdy przycisk ma obszar aktywacji co najmniej 44 px

### Requirement: Języki i responsywność zakładek ustawień
Etykiety zakładek SHALL być przetłumaczone na PL i EN. Pasek zakładek i treść zakładek SHALL zachowywać czytelność w trybie ciemnym. Formularze w zakładkach SHALL używać istniejących etykiet powiązanych z polami, komunikatów błędów dostępnych dla czytników ekranu oraz stylów `dark:` i responsywnych bez nowych sztywnych szerokości.

#### Scenario: Angielskie etykiety zakładek
- **WHEN** użytkownik zmieni interfejs na angielski i otworzy ustawienia
- **THEN** zakładki mają etykiety angielskie: "Public Profile", "General", "Commercial Apiaries", "Varroa Monitoring", "Mating Apiaries", "Queen Rearing"
- **AND** pola w zakładkach są przetłumaczone

#### Scenario: Wąski ekran i tryb ciemny
- **WHEN** użytkownik otworzy ustawienia na ekranie 375 px w trybie ciemnym
- **THEN** pasek zakładek zawija się bez wyjścia poza ekran
- **AND** formularze w aktywnej zakładce mają czytelny kontrast oraz widoczny fokus