# Spec Delta: hive-note-tagging

## Purpose

Dodaje opcjonalne tagi do notatek uli, aby użytkownik mógł oznaczać wpisy tematycznie i filtrować listę notatek po jednym tagu bez nowych kolekcji Firestore.

## ADDED Requirements

### Requirement: Tags are stored on the existing note
Każda notatka SHALL mieć opcjonalną listę tagów (`tags: List String`), domyślnie pustą. Tagi SHALL być zapisywane w istniejącym dokumencie `hives/{hiveId}/notes` razem z tekstem notatki. Aplikacja SHALL NOT tworzyć nowej kolekcji, dokumentu tagu ani indeksu tylko na potrzeby tagowania.

#### Scenario: New note without tags
- **WHEN** użytkownik zapisze notatkę bez wybrania żadnego tagu
- **THEN** notatka powstaje z pustą listą tagów
- **AND** jej tekst i pozostałe pola są takie jak dotychczas

#### Scenario: Legacy note without a tags field
- **GIVEN** istnieje notatka zapisana przed wdrożeniem tagów
- **WHEN** aplikacja wczyta tę notatkę
- **THEN** notatka ma pustą listę tagów
- **AND** jest widoczna i edytowalna bez migracji danych

#### Scenario: Note created by another feature
- **GIVEN** notatka powstała przez pomiar warrozy albo inną akcję automatyczną
- **WHEN** użytkownik otworzy kartę ula
- **THEN** notatka jest widoczna bez tagów
- **AND** można dodać jej tagi przez zwykłą edycję notatki

### Requirement: Predefined tag list
Aplikacja SHALL udostępniać stałą listę tagów: `warroza`, `karmienie`, `matka`, `przeglad`, `leczenie`, `inne`, z etykietami „Warroza”, „Karmienie”, „Matka”, „Przegląd”, „Leczenie”, „Inne” w języku polskim i odpowiadającymi im etykietami angielskimi. W danych SHALL być przechowywany stabilny klucz, a nie przetłumaczona etykieta.

#### Scenario: Predefined tags are visible
- **WHEN** użytkownik otworzy edytor tagów nowej notatki
- **THEN** widzi sześć standardowych tagów z etykietami w aktywnym języku
- **AND** może zaznaczyć lub odznaczyć każdy z nich

#### Scenario: Interface language changes
- **GIVEN** notatka ma tag `warroza`
- **WHEN** użytkownik przełączy język interfejsu z polskiego na angielski
- **THEN** ten sam tag jest wyświetlany jako „Varroa”
- **AND** jego zapisany klucz pozostaje `warroza`

### Requirement: Custom tags
Aplikacja SHALL pozwalać dodać własny tag jako tekst. Własny tag SHALL być przycięty z białych znaków, SHALL mieć co najmniej 1 i co najwyżej 24 znaki oraz SHALL być porównywany bez rozróżniania wielkości liter. Wpis odpowiadający standardowemu kluczowi albo etykiecie SHALL być zamieniany na tag standardowy zamiast tworzyć duplikat.

#### Scenario: Add a custom tag
- **WHEN** użytkownik wpisze `Wiosna 2026` i doda tag
- **THEN** notatka otrzymuje własny tag `Wiosna 2026`
- **AND** tag jest widoczny jako chip na karcie notatki

#### Scenario: Trim and reject an empty custom tag
- **WHEN** użytkownik spróbuje dodać tag składający się wyłącznie z białych znaków
- **THEN** tag nie zostaje dodany
- **AND** formularz pokazuje krótki błąd

#### Scenario: Custom tag matches a predefined label
- **WHEN** użytkownik wpisze `warroza`, `Warroza` albo `Varroa`
- **THEN** zamiast własnego tagu zostaje wybrany standardowy tag `warroza`
- **AND** na notatce nie pojawia się duplikat

#### Scenario: Custom tag is too long
- **WHEN** użytkownik wpisze tag dłuższy niż 24 znaki
- **THEN** formularz pokazuje błąd o maksymalnej długości
- **AND** tag nie zostaje dodany

### Requirement: Tag limit and duplicates
Notatka SHALL mieć co najwyżej 5 tagów. Aplikacja SHALL odrzucać duplikaty porównywane bez rozróżniania wielkości liter i bez skrajnych białych znaków.

#### Scenario: Fifth tag is allowed
- **GIVEN** notatka ma cztery tagi
- **WHEN** użytkownik doda piąty tag
- **THEN** tag zostaje dodany
- **AND** edytor blokuje dodanie kolejnego

#### Scenario: Duplicate tag is ignored
- **GIVEN** notatka ma tag `Karmienie`
- **WHEN** użytkownik spróbuje dodać `karmienie` albo ` Karmienie `
- **THEN** lista tagów pozostaje bez zmian
- **AND** użytkownik widzi informację, że tag już istnieje

### Requirement: Add and edit tags with a note
Tworzenie notatki SHALL pozwalać wybrać tagi przed zapisem. Edycja notatki SHALL wczytać jej tagi do edytora i SHALL zapisywać zmienioną listę razem z tekstem. Anulowanie edycji SHALL NOT zmieniać zapisanych tagów.

#### Scenario: Save a note with tags
- **WHEN** użytkownik wpisze notatkę, wybierze tagi `warroza` i `leczenie`, a następnie zapisze
- **THEN** notatka powstaje z tymi dwoma tagami
- **AND** tagi są widoczne na karcie notatki

#### Scenario: Edit tags of an existing note
- **GIVEN** notatka ma tag `przeglad`
- **WHEN** użytkownik usunie ten tag, doda `karmienie` i zapisze edycję
- **THEN** notatka ma wyłącznie tag `karmienie`
- **AND** zmiana jest widoczna po ponownym wczytaniu notatek

#### Scenario: Cancel editing
- **GIVEN** użytkownik rozpoczął edycję tagów notatki
- **WHEN** anuluje edycję
- **THEN** zapisane tagi pozostają bez zmian

#### Scenario: Clearing all tags
- **GIVEN** notatka ma tagi
- **WHEN** użytkownik usunie wszystkie tagi i zapisze
- **THEN** notatka pozostaje widoczna z pustą listą tagów
- **AND** nie znika z listy notatek

### Requirement: Tag chips on note cards
Karta notatki SHALL pokazywać jej tagi jako czytelne chipy. Kliknięcie chipu SHALL ustawiać filtr listy notatek na ten tag. Chipy SHALL NOT zastępować ani ukrywać tekstu notatki.

#### Scenario: Note with tags
- **GIVEN** notatka ma dwa tagi
- **WHEN** użytkownik wyświetla listę notatek
- **THEN** oba tagi są widoczne jako osobne chipy
- **AND** pełny tekst notatki pozostaje widoczny

#### Scenario: Click a tag chip
- **WHEN** użytkownik kliknie chip tagu na karcie notatki
- **THEN** lista notatek zostaje przefiltrowana do tego tagu
- **AND** pasek filtrów pokazuje ten tag jako aktywny

### Requirement: Filter notes by one tag
Sekcja „Notatki” SHALL mieć pasek filtrów z pozycją „Wszystkie” oraz tagami występującymi w aktualnie wczytanych notatkach. Wybranie tagu SHALL pokazywać wyłącznie notatki z tym tagiem. Ponowne kliknięcie aktywnego tagu albo wybór „Wszystkie” SHALL przywracać pełną listę. Filtr SHALL być stanem sesyjnym i SHALL resetować się przy przejściu do innej karty ula.

#### Scenario: Filter by a tag
- **GIVEN** wczytane notatki mają tagi `warroza`, `karmienie` i `przeglad`
- **WHEN** użytkownik wybierze `warroza`
- **THEN** widzi wyłącznie notatki z tagiem `warroza`
- **AND** pozostałe notatki są ukryte do czasu wyczyszczenia filtra

#### Scenario: Clear the filter
- **GIVEN** aktywny jest filtr tagu
- **WHEN** użytkownik kliknie ten sam tag ponownie albo wybierze „Wszystkie”
- **THEN** lista pokazuje wszystkie wczytane notatki
- **AND** żaden tag nie jest oznaczony jako aktywny

#### Scenario: No notes match the filter
- **GIVEN** aktywny jest filtr tagu
- **WHEN** wśród wczytanych notatek nie ma już żadnej z tym tagiem
- **THEN** widok pokazuje czytelny stan pusty dla filtra
- **AND** nadal pozwala wyczyścić filtr albo wczytać więcej notatek

#### Scenario: Load more with an active filter
- **GIVEN** aktywny jest filtr tagu, a dostępne są starsze notatki
- **WHEN** użytkownik kliknie „Pokaż więcej”
- **THEN** kolejne notatki zostają wczytane
- **AND** filtr pozostaje aktywny i obejmuje nowo wczytane notatki

#### Scenario: Filter resets for another hive
- **GIVEN** użytkownik ustawił filtr w jednym ulu
- **WHEN** przejdzie do notatek innego ula
- **THEN** filtr jest wyczyszczony
- **AND** widoczne są wszystkie notatki nowego ula

### Requirement: Tagging is available for every hive
Tagowanie SHALL być dostępne w każdej karcie ula korzystającej z istniejącej sekcji „Notatki”, niezależnie od typu pasieki. Aplikacja SHALL NOT ukrywać tagów ani filtra tylko dlatego, że ul nie jest towarem.

#### Scenario: Tag a note in a non-commercial hive
- **GIVEN** użytkownik otworzy kartę ula spoza pasieki towarowej
- **WHEN** doda notatkę i wybierze tag
- **THEN** tag zostaje zapisany i wyświetlony tak samo jak w ulu towarowym

#### Scenario: Commercial hive
- **GIVEN** użytkownik otworzy kartę ula towarowego
- **WHEN** otworzy sekcję „Notatki”
- **THEN** widzi edytor tagów, chipy i pasek filtrów

### Requirement: Persistence and error handling
Zapis tagów SHALL korzystać z istniejących portów notatek. Błąd zapisu SHALL zachować tekst i tagi w formularzu oraz SHALL pokazać komunikat błędu. Po udanym zapisie formularz SHALL zostać wyczyszczony wraz z wybranymi tagami.

#### Scenario: Successful save clears the tag editor
- **WHEN** notatka z tagami zostanie zapisana poprawnie
- **THEN** pole tekstowe i wybrane tagi są puste
- **AND** nowa notatka pojawia się na liście z tagami

#### Scenario: Save failure
- **GIVEN** użytkownik wypełnił notatkę i wybrał tagi
- **WHEN** zapis notatki się nie powiedzie
- **THEN** tekst i tagi pozostają w formularzu
- **AND** widoczny jest komunikat błędu
