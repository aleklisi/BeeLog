# ui-theme-colors Specification

## Purpose
Określa zasady kolorystyki interfejsu BeeLog, w tym kontrast w motywach jasnym i ciemnym, wyróżnianie akcji usuwania oraz spójne kolory stanów ulików weselnych.

## Requirements

### Requirement: Zielona paleta interfejsu z wysokim kontrastem tekstu (Light i Dark)
Interfejs BeeLog MUST stosować spójną zieloną paletę z czytelnym kontrastem w obu motywach. Akcje tworzenia, zapisu i zatwierdzania SHALL używać zielonej roli głównej; akcje drugorzędne i anulujące — drugorzędnej lub neutralnej. Nawigacja SHALL stosować rolę specyficzną dla widoku, a domyślnie drugorzędną lub neutralną; nawigacja w widokach pasieczysk i uli SHALL używać roli głównej zgodnie z `apiary-views` i `commercial-hives-button-colors`. Rola MUST być rozpoznawalna także poza kolorem.

#### Scenario: Kontrast przycisków głównych i drugorzędnych w obu motywach
- **WHEN** użytkownik ogląda przyciski główne lub drugorzędne w trybie jasnym lub ciemnym (`dark:`)
- **THEN** tekst na przycisku ma wysoki kontrast względem tła (np. jasny tekst na głębokiej zieleni lub ciemny tekst na jasnym odcieniu `lime`), a stan `hover` oraz `focus` jest wyraźnie widoczny

#### Scenario: Powierzchnie i pola formularzy w spójnej palecie
- **WHEN** użytkownik korzysta z kart, paneli lub pól formularzy w trybie jasnym lub ciemnym
- **THEN** powierzchnie zachowują spójny kontrast z tekstem i etykietami, a aktywne pole formularza (`focus`) wyróżnia się spójnym zielonym/limonkowym obramowaniem lub pierścieniem

#### Scenario: Nawigacja z widoków pasiecznych i uli
- **WHEN** użytkownik korzysta z akcji nawigacji z widoku pasieczyska, ula towarowego lub szczegółów uliku weselnego
- **THEN** akcja używa ciemnozielonej roli głównej zgodnie z wymaganiami tych widoków
- **AND** nawigacja w widokach bez bardziej szczegółowej reguły pozostaje drugorzędna lub neutralna

### Requirement: Czerwone przyciski akcji usuwania
Przyciski oraz akcje powodujące usunięcie zasobu lub elementu MUST używać wspólnego czerwonego stylu destrukcyjnego, odróżnialnego od pozostałych ról akcji. Przyciski usuwania MUST zachować czytelny kontrast w obu motywach, a ich rola nie może być rozpoznawalna wyłącznie po kolorze.

#### Scenario: Rozpoznawalność akcji usuwania na liście i w formularzu/potwierdzeniu
- **WHEN** przy elemencie lub w panelu akcji dostępny jest przycisk usuwania
- **THEN** przycisk posiada czerwoną stylistykę z czytelnym tekstem w trybie jasnym oraz ciemnym (`dark:`), a jego etykieta lub położenie odróżnia go od innych akcji

### Requirement: Spójność przycisków zmiany stanów ulików weselnych z osią czasu
Przyciski zmiany stanów ulików weselnych — **(B)** Bezmatek, **(M)** Matecznik, **(N)** Matka nieunasienniona, **(PNU)** Potencjalnie nieunasienniona, **(UNC)** Matka unasienniona oraz **(PUNC)** Potencjalnie unasieniona czerwiąca — MUSZĄ odzwierciedlać kolory przypisane tym stanom na osi czasu.

Przyciski stanów MUST zachować zgodność kolorów z osią czasu.

#### Scenario: Dopasowanie koloru przycisku stanu do osi czasu
- **WHEN** użytkownik wyświetla przyciski zmiany stanu ulika weselnego obok lub w powiązaniu z osią czasu
- **THEN** kolorystyka każdego przycisku stanu (`(B)`, `(M)`, `(N)`, `(PNU)`, `(UNC)`, `(PUNC)`) odpowiada kolorowi danego stanu na osi czasu z zachowaniem czytelnego kontrastu tekstu w trybie jasnym i ciemnym

#### Scenario: Wizualne wyróżnienie aktualnie wybranego/aktywnego stanu
- **WHEN** ulik weselny ma przypisany konkretny stan (`(B)`, `(M)`, `(N)`, `(PNU)`, `(UNC)` lub `(PUNC)`) lub użytkownik wybiera dany stan
- **THEN** odpowiadający mu przycisk jest wizualnie wyróżniony (np. grubszym obramieniem, pierścieniem `ring` lub stanem aktywnym `aria-pressed`), podczas gdy inne stany pozostają czytelne i gotowe do wyboru

### Requirement: Ciemnozielone akcje nawigacji, dodawania i przełączania motywu w ustawieniach
Przycisk powrotu z Ustawień, przyciski dodawania elementów list oraz przycisk przełączania motywu MUST używać ciemnozielonej stylistyki z tekstem o czytelnym kontraście w motywie jasnym i ciemnym.

#### Scenario: Rozpoznanie podstawowych akcji
- **WHEN** użytkownik ogląda przycisk powrotu, dodawania lub przełączania motywu w Ustawieniach w dowolnym motywie
- **THEN** przyciski są ciemnozielone, mają czytelny tekst i wyraźne stany `hover` oraz `focus`

### Requirement: Jasnozielone akcje zwijania sekcji
Przyciski zwijania i rozwijania sekcji Ustawień MUST używać jasnozielonej stylistyki z czytelnym tekstem w obu motywach oraz zachowywać bieżące zachowanie `aria-expanded`.

#### Scenario: Rozpoznanie akcji pomocniczych
- **WHEN** użytkownik ogląda lub aktywuje przycisk zwijania albo rozwijania sekcji
- **THEN** przycisk ma jasnozieloną powierzchnię, czytelny tekst, wyraźne stany `hover` i `focus` oraz właściwą wartość `aria-expanded`

### Requirement: Czerwone akcje usuwania i anulowania w ustawieniach
Akcje usuwania elementów z list, rozpoczęcia usuwania konta oraz anulowania potwierdzenia usunięcia MUST używać czerwonej stylistyki z czytelnym kontrastem w obu motywach. Kompaktowe akcje ikonowe MUST pozostać rozpoznawalne i dostępne dla czytników ekranu.

#### Scenario: Rozpoznanie usuwania i anulowania
- **WHEN** użytkownik ogląda akcję usunięcia elementu listy, rozpoczęcia usuwania konta albo anulowania potwierdzenia
- **THEN** akcja jest czerwona, a jej tekst, etykieta dostępności oraz stany `hover` i `focus` pozostają czytelne w motywie jasnym i ciemnym

### Requirement: Wysoki kontrast i widoczne stany interakcji przycisków ustawień
Tekst oraz obramowanie przycisków Ustawień MUST pozostać czytelne względem tła w motywie jasnym i ciemnym, a stan fokusu klawiatury MUST być widoczny.

#### Scenario: Obsługa przycisków klawiaturą w obu motywach
- **GIVEN** użytkownik korzysta z motywu jasnego albo ciemnego
- **WHEN** przenosi fokus klawiaturą na przycisk w Ustawieniach
- **THEN** widoczny wskaźnik fokusu odróżnia przycisk od otoczenia, a tekst pozostaje czytelny
