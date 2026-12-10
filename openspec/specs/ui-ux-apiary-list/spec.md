# ui-ux-apiary-list

## Purpose

Widok listy pasieczysk (`ApiaryList`) — wyświetla pasieki towarowe i weselne jako karty, z alertami uwagi dla ulików wymagających akcji, filtrem typu pasieczyska, sekcją Zapotrzebowanie i możliwością zmiany kolejności pasieczysk przez przeciąganie.

## Stan obecny (analiza)

- Karty pasieczysk układają się w jednej kolumnie z `gap-15px` — dobrze na telefonie, marnuje place na laptopie.
- Przycisk alertu uwagi („!”) ma ok. 22px i mały padding — poniżej celu dotykowego 44px, trudny w trafieniu palcem.
- Przyciski edycji („✏️”) i usuwania („🗑️”) to kompaktowe przyciski z emoji — małe cele dotykowe, słabo widoczne etykiety (tytyły `title` istnieją, ale brak widocznych etykiet tekstowych).
- Nagłówek: tytuł plus pojedynczy przycisk „Dodaj pasieczysko” — na wąskim ekranie mieści się, ale przy większej liczbie akcji mógłby się nakładać.
- Długie nazwy pasieczysk mają `overflow-wrap: anywhere` — poprawnie.
- Brak widocznego uchwytu do przeciągania na karcie; reorder możliwy tylko przez przeciąganie całej karty (trudne na telefonie), brak alternatywy klawiaturowej na tym widoku (w przeciwieństwie do widoku uli).

## Możliwości poprawy UI/UX

### Telefon
- Karty na pełną szerokość, pojedyncza kolumna, min. 44px cele dla akcji na karcie (alert, edycja, usunięcie).
- Alert uwagi i akcje układane w jeden wiersz pod nazwą lub w zwartej grupie z etykietami.
- Przycisk „Dodaj pasieczysko” na pełną lub dużą szerokość w nagłówku.

### Laptop
- Karty w siatce wielokolumnowej (np. 2–3 kolumny) z zachowaniem odstępów.
- Nagłówek z tytułem i akcjami obok siebie.
- Sekcja Zapotrzebowanie może być rozwijana obok listy lub pod nią na pełnej szerokości.

## Requirements

### Requirement: Karty pasieczysk responsywne
Karty pasieczysk MUST układać się w jednej kolumnie na telefonie i w wielokolumnowej siatce na laptopie, bez nakładania się elementów.

#### Scenario: Karty na telefonie
- **WHEN** użytkownik otwiera listę pasieczysk na ekranie 375px
- **THEN** każda karta zajmuje pełną lub niemal pełną szerokość ekranu
- **AND** karty nie nachodzą na siebie ani nie wychodzą poza viewport

#### Scenario: Karty na laptopie
- **WHEN** użytkownik otwiera listę pasieczysk na ekranie 1280px
- **THEN** karty układają się w siatkę wielokolumnową
- **AND** każda karta ma wyraźne odstępy od sąsiednich

### Requirement: Cele dotykowe akcji na karcie pasieczyska
Każda interaktywna akcja na karcie (alert uwagi, edycja, usunięcie, przejście do szczegółów) MUST mieć cel dotykowy co najmniej 44px wysokości na telefonie.

#### Scenario: Akcja alertu uwagi na telefonie
- **WHEN** użytkownik dotyka przycisku alertu uwagi („!”) na karcie uлика na ekranie 375px
- **THEN** akcja jest uruchamiana i wyświetla podpowiedź z listą ulików wymagających akcji
- **AND** przycisk ma co najmniej 44px wysokości

#### Scenario: Akcja usunięcia pasieczyska na telefonie
- **WHEN** użytkownik dotyka przycisku usuwania pasieczyska na ekranie 375px
- **THEN** otwiera się potwierdzenie usunięcia
- **AND** przycisk usuwania jest wizualnie odróżnialny od przycisku edycji (kolorystyka destructive vs neutralna)

### Requirement: Nagłówek widoku bez nakładania się na wąskim ekranie
Nagłówek z tytułem i przyciskiem „Dodaj pasieczysko” MUST na wąskim ekranie układać przycisk poniżej tytułu lub zawijać do następnego wiersza, zachowując czytelne etykiety.

#### Scenario: Nagłówek na ekranie 375px
- **WHEN** użytkownik otwiera listę pasieczysk na ekranie 375px
- **THEN** tytuł i przycisk „Dodaj pasieczysko” są w pełni widoczne i nie nachodzą na siebie
- **AND** etykiety przycisków nie są przycinane
