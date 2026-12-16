# akcje-ule-towarowe

## MODIFIED Requirements

### Requirement: Sekcja Akcje w karcie ula towarowego
Karta ula towarowego SHALL zawierać sekcję **„Szybka notatka”** (dawniej „Akcje”) z pięcioma przyciskami: **Odkład bez matki**, **Odkład z matką**, **Zsyaniec**, **Ścinanie mateczników** i **Miodobranie**. Sekcja SHALL być renderowana w zakładce „Stan ula i notatki”, a nie jako osobna zakładka, i SHALL być widoczna wyłącznie dla uli towarowych.

#### Scenario: Sekcja Akcje widoczna dla ula towarowego
- **WHEN** użytkownik otworzy szczegóły ula towarowego (domyślnie aktywna zakładka „Stan ula i notatki”)
- **THEN** sekcja „Szybka notatka” jest widoczna w karcie ula
- **AND** zawiera pięć przycisków: Odkład bez matki, Odkład z matką, Zsyaniec, Ścinanie mateczników, Miodobranie

#### Scenario: Sekcja Akcje niewidoczna dla ulika weselnego
- **WHEN** użytkownik otworzy szczegóły ulika weselnego
- **THEN** sekcja „Szybka notatka” nie jest widoczna w karcie ulika

#### Scenario: Przyciski mają etykiety i test id
- **WHEN** użytkownik wyświetla sekcję „Szybka notatka”
- **THEN** każdy przycisk ma etykietę w aktualnym języku (PL/EN) oraz atrybut `data-testid`

#### Scenario: Brak sekcji w pozostałych zakładkach
- **WHEN** użytkownik przełączy kartę ula towarowego na zakładkę „Matka” albo „Ustawienia”
- **THEN** sekcja „Szybka notatka” nie jest widoczna

### Requirement: Dostępność, języki i motywy
Wszystkie nowe etykiety, przyciski, komunikaty, popupy i nagłówki SHALL być dostępne w języku polskim i angielskim i SHALL zmieniać się natychmiast po zmianie języka. Kontrolki SHALL być obsługiwane z klawiatury, SHALL mieć czytelny fokus i obszar aktywacji co najmniej 44 px. Popup SHALL mieć `role="dialog"`, tytuł, początkowe skupienie, zamykanie Escape i powrót fokusu.

#### Scenario: Przełączanie języka
- **WHEN** użytkownik zmieni język z polskiego na angielski
- **THEN** wszystkie nowe etykiety, przyciski i komunikaty sekcji „Szybka notatka” są w języku angielskim

#### Scenario: Obsługa klawiatury i Escape w popupie
- **WHEN** użytkownik porusza się klawiaturą po sekcji „Szybka notatka” i popupie
- **THEN** wszystkie akcje są osiągalne, fokus jest widoczny, a Escape zamyka popup bez zapisu z powrotem fokusu do przycisku

#### Scenario: Tryb ciemny i wąski ekran
- **WHEN** użytkownik otworzy sekcję „Szybka notatka” lub popup w trybie ciemnym na wąskim ekranie
- **THEN** tekst, pola, przyciski i komunikaty mają czytelny kontrast
- **AND** sekcja nie wychodzi poza ekran i pozostaje przewijalna
