# commercial-hive-breeding-evaluation

## MODIFIED Requirements

### Requirement: Globalny przełącznik oceny hodowlanej
Ustawienia użytkownika SHALL przechowywać flagę `enableBreedingEvaluation` (boolean), domyślnie `false` dla nowego użytkownika i dla istniejących ustawień bez tego pola. Przełącznik **„Włącz ule w ocenie hodowlanej”** SHALL znajdować się w sekcji **Pasieczyska towarowe** bezpośrednio pod **„Włącz Pasieczyska Towarowe”**, SHALL być aktywny tylko przy włączonym module towarowym i SHALL zapisywać się w `users/{uid}`.

#### Scenario: Nowy użytkownik ma ocenę wyłączoną
- **WHEN** nowy użytkownik otworzy Ustawienia i sekcję Pasieczyska towarowe
- **THEN** przełącznik „Włącz ule w ocenie hodowlanej” jest odznaczony
- **AND** flaga `enableBreedingEvaluation` ma wartość `false`

#### Scenario: Stare ustawienia bez pola oceny
- **WHEN** aplikacja wczytuje ustawienia użytkownika, które nie zawierają pola `enableBreedingEvaluation`
- **THEN** aplikacja przyjmuje `false` i nie zmienia pozostałych ustawień
- **AND** użytkownik nie widzi checkboxa „Ul w ocenie” w szczegółach ula

#### Scenario: Włączenie oceny jest trwałe
- **WHEN** użytkownik zaznaczy „Włącz ule w ocenie hodowlanej” i ponownie się zaloguje
- **THEN** przełącznik pozostaje zaznaczony
- **AND** flaga `enableBreedingEvaluation` ma wartość `true`

#### Scenario: Moduł towarowy wyłączony
- **WHEN** użytkownik wyłączy „Włącz Pasieczyska Towarowe”
- **THEN** przełącznik oceny hodowlanej jest nieaktywny i pokazuje wyjaśnienie
- **AND** zapisana wartość `enableBreedingEvaluation` pozostaje bez zmian

#### Scenario: Wyłączenie oceny nie usuwa danych
- **WHEN** użytkownik wyłączy globalny przełącznik oceny, mimo że istnieją ule z flagą „Ul w ocenie” i notatki z przeglądami
- **THEN** checkbox „Ul w ocenie” oraz zakładka „Ocena” są ukryte
- **AND** flagi uli i notatki pozostają w Firestore
- **AND** ponowne włączenie oceny przywraca widoczność dla uli z zapisaną flagą

### Requirement: Flaga „Ul w ocenie”
Ul towarowy SHALL przechowywać `breedingEvaluationEnabled` (boolean, domyślnie `false`). Przy włączonej ocenie globalnej zakładka **„Ustawienia”** karty ula SHALL zawierać — w grupie przełączników funkcji na górze — checkbox **„Ul w ocenie”**, który zapisuje zmianę natychmiast. Zaznaczenie SHALL pokazywać zakładkę **„Ocena”**; odznaczenie SHALL ją ukrywać. Uliki weselne SHALL NOT mieć tej flagi ani zakładki.

#### Scenario: Domyślnie ul nie jest w ocenie
- **WHEN** użytkownik otworzy szczegóły ula towarowego po raz pierwszy
- **THEN** checkbox „Ul w ocenie” jest odznaczony
- **AND** pole `breedingEvaluationEnabled` ma wartość `false`
- **AND** zakładka „Ocena” nie jest widoczna na pasku

#### Scenario: Zaznaczenie ula do oceny
- **WHEN** użytkownik zaznaczy „Ul w ocenie”
- **THEN** pole `breedingEvaluationEnabled` zostaje zapisane jako `true`
- **AND** na pasku karty pojawia się zakładka „Ocena”
- **AND** aktywna pozostaje bieżąca zakładka, dopóki użytkownik jej nie zmieni

#### Scenario: Sekcja oceny przy zwiniętych ustawieniach
- **WHEN** ul ma zaznaczone „Ul w ocenie”, a użytkownik pracuje w zakładce „Stan ula i notatki”
- **THEN** zakładka „Ocena” pozostaje widoczna na pasku
- **AND** formularz oceny nie jest duplikowany wewnątrz zakładki „Ustawienia”

#### Scenario: Odznaczenie ula
- **WHEN** użytkownik odznaczy „Ul w ocenie”
- **THEN** pole `breedingEvaluationEnabled` zostaje zapisane jako `false`
- **AND** zakładka „Ocena” znika z paska
- **AND** istniejące notatki z przeglądami pozostają w sekcji „Notatki”

#### Scenario: Uliki weselne bez oceny
- **WHEN** użytkownik otworzy szczegóły ulika weselnego
- **THEN** widok nie zawiera checkboxa „Ul w ocenie” ani zakładki „Ocena”

### Requirement: Zapis przeglądu jako normalnej notatki
Formularz SHALL NOT zapisywać odpowiedzi automatycznie. Przycisk **„Zapisz przegląd”** SHALL tworzyć dokładnie jedną nową notatkę w `hives/{hiveId}/notes` przez istniejący mechanizm notatek, z autorem bieżącego użytkownika, znacznikiem czasu i polem pomocniczym `breedingEvaluation == true`. Data przeglądu SHALL być wymagana, domyślnie dzisiejsza i SHALL NOT być przyszła. Zapis SHALL NOT tworzyć nowej kolekcji ani dokumentu oceny. Po sukcesie formularz SHALL się wyczyścić; po błędzie SHALL zachować dane.

#### Scenario: Zapis tworzy notatkę
- **WHEN** użytkownik wypełni formularz i kliknie „Zapisz przegląd”
- **THEN** w `hives/{hiveId}/notes` powstaje jedna nowa notatka
- **AND** notatka ma autora bieżącego użytkownika, znacznik czasu i `breedingEvaluation == true`
- **AND** notatka pojawia się w istniejącej sekcji „Notatki” oraz na liście zakładki „Ocena”

#### Scenario: Zapis bez kompletu odpowiedzi
- **WHEN** użytkownik poda tylko datę przeglądu i kliknie „Zapisz przegląd”
- **THEN** zapis jest dozwolony
- **AND** notatka zawiera wszystkie pytania z „—” w miejscach bez odpowiedzi

#### Scenario: Data przyszła jest odrzucana
- **WHEN** użytkownik ustawi datę przeglądu późniejszą niż dzisiaj
- **THEN** formularz pokazuje błąd przy dacie
- **AND** notatka nie zostaje utworzona

#### Scenario: Brak automatycznego zapisu
- **WHEN** użytkownik zmienia odpowiedzi, nie klikając „Zapisz przegląd”
- **THEN** żadna notatka ani dokument Firestore nie zostają zapisane z powodu samej zmiany odpowiedzi

#### Scenario: Sukces czyści formularz
- **WHEN** zapis notatki zakończy się powodzeniem
- **THEN** odpowiedzi formularza są wyczyszczone, a data wraca do dzisiejszej
- **AND** zakładka „Ocena” pozostaje aktywna i pokazuje potwierdzenie

#### Scenario: Błąd zachowuje dane
- **WHEN** zapis notatki zakończy się błędem
- **THEN** wszystkie wpisane odpowiedzi pozostają w formularzu
- **AND** użytkownik widzi komunikat błędu

#### Scenario: Zwijanie nie czyści szkicu
- **WHEN** użytkownik wypełni część formularza, przełączy na inną zakładkę karty i wróci do zakładki „Ocena”
- **THEN** wcześniejsze odpowiedzi nadal są widoczne
- **AND** nie nastąpił zapis do Firestore ani `localStorage`

#### Scenario: Każdy zapis to nowa notatka
- **WHEN** użytkownik zapisze przegląd dwa razy
- **THEN** w notatkach ula znajdują się dwie osobne notatki z przeglądem
- **AND** żadna z nich nie jest nadpisywana przez drugą

#### Scenario: Edycja i usuwanie notatki
- **WHEN** użytkownik edytuje lub usuwa notatkę z przeglądem
- **THEN** używa istniejących akcji notatek
- **AND** aplikacja nie próbuje synchronizować zmian z osobnym dokumentem oceny

### Requirement: Eksport bieżącego ula
W zakładce **„Ocena”**, przy formularzu przeglądu, SHALL być widoczny przycisk **„Eksportuj dane z oceny”**, który otwiera okno **„Od”/„Do”**. Eksport SHALL obejmować wyłącznie bieżący ul, SHALL filtrować włącznie po dacie przeglądu z fallbackiem na datę zapisu i SHALL generować CSV przez istniejący mechanizm pobierania. Brak danych SHALL pokazywać komunikat bez pustego pliku. Kolumny SHALL odpowiadać wymaganiu **„Format pliku CSV”**.

#### Scenario: Otwarcie okna eksportu ula
- **WHEN** użytkownik kliknie „Eksportuj dane z oceny” w zakładce „Ocena”
- **THEN** otwiera się okno z polami „Od” i „Do”
- **AND** domyślny zakres obejmuje od 1 stycznia bieżącego roku do dzisiaj

#### Scenario: Eksport tylko bieżącego ula
- **WHEN** użytkownik potwierdzi eksport dla bieżącego ula
- **THEN** CSV zawiera wyłącznie przeglądy tego ula
- **AND** przeglądy innych uli nie są uwzględnione

#### Scenario: Zakres włączny
- **WHEN** użytkownik ustawi „Od” i „Do” równe dacie przeglądu
- **THEN** ten przegląd jest uwzględniony w eksporcie
- **AND** przeglądy spoza zakresu nie są uwzględnione

#### Scenario: Filtr po dacie przeglądu
- **WHEN** przegląd ma datę wcześniejszą niż data zapisu notatki
- **THEN** eksport kwalifikuje go według daty przeglądu
- **AND** używa daty zapisu tylko wtedy, gdy data przeglądu jest nieczytelna

#### Scenario: Nieprawidłowy zakres
- **WHEN** użytkownik ustawi „Do” wcześniejsze niż „Od” lub poda nieprawidłową datę
- **THEN** okno pokazuje błąd i nie generuje pliku

#### Scenario: Brak przeglądów w zakresie
- **WHEN** w wybranym zakresie nie ma notatek z przeglądem
- **THEN** aplikacja pokazuje komunikat o braku danych
- **AND** nie pobiera pustego pliku

#### Scenario: Nazwa pliku
- **WHEN** eksport bieżącego ula zostanie wygenerowany
- **THEN** nazwa pliku zawiera identyfikator ula oraz zakres dat
- **AND** nazwa nie zawiera znaków niebezpiecznych dla systemu plików

### Requirement: Dostępność, języki i motywy
Wszystkie nowe etykiety, opcje, komunikaty, nagłówki CSV i opisy SHALL być dostępne w języku polskim i angielskim i SHALL zmieniać się natychmiast po zmianie języka. Kontrolki SHALL być obsługiwane z klawiatury, SHALL mieć czytelny fokus i obszar aktywacji co najmniej 44 px. Okno eksportu SHALL mieć `role="dialog"`, tytuł, początkowe skupienie, zamykanie Escape i powrót fokusu. Widok SHALL zachowywać czytelność w obu motywach i na wąskich ekranach.

#### Scenario: Przełączanie języka
- **WHEN** użytkownik zmieni język z polskiego na angielski
- **THEN** wszystkie nowe etykiety, opcje, przyciski, komunikaty i nagłówki CSV są w języku angielskim
- **AND** stabilne klucze notatki pozostają niezmienione

#### Scenario: Obsługa klawiatury
- **WHEN** użytkownik porusza się klawiaturą po checkboxach, zakładkach karty, formularzu i oknie eksportu
- **THEN** wszystkie akcje są osiągalne, fokus jest widoczny, a Enter lub Space aktywują kontrolki

#### Scenario: Zamknięcie okna eksportu
- **WHEN** użytkownik naciśnie Escape w oknie eksportu
- **THEN** okno zamyka się bez generowania pliku
- **AND** fokus wraca do przycisku, który otworzył okno

#### Scenario: Tryb ciemny i wąski ekran
- **WHEN** użytkownik otworzy formularz lub okno eksportu w trybie ciemnym na wąskim ekranie
- **THEN** tekst, pola, przyciski i komunikaty mają czytelny kontrast
- **AND** formularz nie wychodzi poza ekran i pozostaje przewijalny

## REMOVED Requirements

### Requirement: Zwijana sekcja „Przegląd do oceny”
**Reason:** Formularz oceny nie jest już zwijaną sekcją pod „Ustawienia”, tylko treścią zakładki „Ocena” Karty ula towarowego (`commercial-hive-detail-tabs`).
**Migration:** Zachowanie formularza (23 pytania, walidacja, zapis jako notatka, eksport CSV) przenosi wymaganie ADDED „Zakładka «Ocena» z formularzem przeglądu” w tej zmianie; istniejące notatki i eksporty pozostają zgodne.

## ADDED Requirements

### Requirement: Zakładka „Ocena” z formularzem przeglądu
Formularz przeglądu hodowlanego SHALL być renderowany jako treść zakładki „Ocena”, osiągalnej po wybraniu jej na pasku zakładek, bez rozwijania żadnej zwijanej sekcji. Zakładka SHALL być dostępna wyłącznie przy włączonej globalnie ocenie i fladze „Ul w ocenie” ula.

#### Scenario: Formularz dostępny w zakładce Ocena
- **WHEN** użytkownik wybierze zakładkę „Ocena” w karcie ula z zaznaczoną flagą „Ul w ocenie”
- **THEN** widzi formularz przeglądu hodowlanego
- **AND** nie widzi go w żadnej innej zakładce

#### Scenario: Brak zakładki bez flag ula
- **WHEN** użytkownik otworzy kartę ula bez zaznaczonego „Ul w ocenie”
- **THEN** pasek zakładek nie zawiera zakładki „Ocena”
- **AND** formularz przeglądu nie jest renderowany
