# akcje-ule-towarowe Specification

## Purpose
Szybkie rejestrowanie typowych działań pasiecznych w ulu towarowym: odkład bez matki, odkład z matką, zsyaniec, ścinanie mateczników i miodobranie. Każda akcja tworzy jedną notatkę w `hives/{hiveId}/notes` ze znacznikiem `[BeeLog akcja ula]` i kluczami `[AKCJA]`, `[DATA]`, `[RAMEK]` (gdy dotyczy), `[AUTOR]`. Dla odkładów i miodobrania otwiera się popup z pytaniem o liczbę ramek (walidacja ≥ 1), zsyaniec i ścinanie mateczników zapisują notatkę bezpośrednio bez popupu. Sekcja „Szybka notatka” (dawniej „Akcje”) jest widoczna wyłącznie w domyślnej zakładce „Stan ula i notatki” karty ula towarowego, nie w ulikach weselnych, dla zalogowanego właściciela pasieki.

## Requirements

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

### Requirement: Popup z pytaniem o liczbę ramek
Dla akcji **Odkład bez matki**, **Odkład z matką** i **Miodobranie** kliknięcie przycisku SHALL otwierać popup z pytaniem o liczbę ramek (pole liczba całkowita ≥ 1) oraz przyciskami **Zapisz** i **Anuluj**.

#### Scenario: Otwarcie popupu dla odkładu bez matki
- **WHEN** użytkownik kliknie przycisk „Odkład bez matki”
- **THEN** otwiera się popup z polem liczby ramek i przyciskami Zapisz oraz Anuluj

#### Scenario: Otwarcie popupu dla odkładu z matką
- **WHEN** użytkownik kliknie przycisk „Odkład z matką”
- **THEN** otwiera się popup z polem liczby ramek i przyciskami Zapisz oraz Anuluj

#### Scenario: Otwarcie popupu dla miodobrania
- **WHEN** użytkownik kliknie przycisk „Miodobranie”
- **THEN** otwiera się popup z polem liczby ramek i przyciskami Zapisz oraz Anuluj

#### Scenario: Liczba ramek wymagana i większa lub równa 1
- **WHEN** w popupie użytkownik poda liczbę ramek mniejszą niż 1 lub niepodanie liczby i kliknie Zapisz
- **THEN** popup pokazuje komunikat błędu przy polu
- **AND** notatka nie zostaje utworzona
- **AND** popup pozostaje otwarty

#### Scenario: Anulowanie popupu nie tworzy notatki
- **WHEN** użytkownik otworzy popup i kliknie Anuluj lub naciśnie Escape
- **THEN** popup zamyka się bez tworzenia notatki
- **AND** fokus wraca do przycisku, który otworzył popup

---

### Requirement: Brak popupu dla zsyńca i ścinania mateczników
Dla akcji **Zsyaniec** i **Ścinanie mateczników** kliknięcie przycisku SHALL zapisywać notatkę bezpośrednio, bez wyświetlania popupu i bez pola liczby ramek.

#### Scenario: Zapis zsyńca bez popupu
- **WHEN** użytkownik kliknie przycisk „Zsyaniec”
- **THEN** nie otwiera się popupu
- **AND** tworzona jest jedna notatka z typem akcji Zsyaniec

#### Scenario: Zapis ścinania mateczników bez popupu
- **WHEN** użytkownik kliknie przycisk „Ścinanie mateczników”
- **THEN** nie otwiera się popupu
- **AND** tworzona jest jedna notatka z typem akcji Ścinanie mateczników

---

### Requirement: Zapis akcji jako notatka ula
Każda akcja SHALL tworzyć dokładnie jedną nową notatkę w `hives/{hiveId}/notes` przez istniejący mechanizm zapisu notatek, z autorem bieżącego użytkownika, znacznikiem czasu, typem akcji i – gdy dotyczy – liczbą ramek. Zapis SHALL NOT tworzyć nowej kolekcji ani dokumentów poza notatką.

#### Scenario: Zapis notatki z liczbą ramek
- **WHEN** użytkownik w popupie poda liczbę ramek (np. 5) i kliknie Zapisz dla akcji Odkład bez matki
- **THEN** w `hives/{hiveId}/notes` powstaje jedna nowa notatka
- **AND** notatka zawiera typ akcji „Odkład bez matki”, datę, liczbę ramek 5 oraz autora bieżącego użytkownika
- **AND** notatka pojawia się w sekcji „Notatki” karty ula

#### Scenario: Zapis notatki bez liczby ramek
- **WHEN** użytkownik kliknie Zsyaniec
- **THEN** w `hives/{hiveId}/notes` powstaje jedna nowa notatka
- **AND** notatka zawiera typ akcji „Zsyaniec” oraz datę i autora
- **AND** notatka nie zawiera pola liczby ramek

#### Scenario: Każdy zapis to nowa notatka
- **WHEN** użytkownik wykona tę samą akcję dwa razy
- **THEN** w notatkach ula znajdują się dwie osobne notatki
- **AND** żadna z nich nie jest nadpisywana przez drugą

#### Scenario: Brak automatycznego zapisu
- **WHEN** użytkownik otworzy popup, wpisze liczbę ramek, ale nie kliknie Zapisz
- **THEN** żadna notatka ani zapis Firestore nie zostaje utworzony z samej obecności popupu

---

### Requirement: Format notatki z akcją
Notatka z akcją SHALL zaczynać się od znacznika `[BeeLog akcja ula]` i SHALL używać stabilnych kluczy `[AKCJA]`, `[DATA]`, `[RAMEK]` (gdy dotyczy) oraz `[AUTOR]` w formacie `[KLUCZ] etykieta: wartość`. Klucze SHALL być stałe niezależnie od języka; etykiety SHALL być tłumaczone.

#### Scenario: Znacznik i klucze w notatce
- **WHEN** użytkownik zapisze akcję Odkład z matką z 3 ramkami
- **THEN** pierwsza linia notatki to `[BeeLog akcja ula]`
- **AND** notatka zawiera klucze `[AKCJA]`, `[DATA]`, `[RAMEK]` i `[AUTOR]`

#### Scenario: Pole ramek tylko gdy dotyczy
- **WHEN** użytkownik zapisze akcję Zsyaniec
- **THEN** notatka nie zawiera klucza `[RAMEK]`

---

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
