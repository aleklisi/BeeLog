# queen-rearing-resources Specification

## Purpose
Definiuje dedykowany widok zarządzania zasobami wychowu matek pszczelich (matki reproduktorki, startery, finishery i ramki hodowlane) w czterech zakładkach, nawigację pomiędzy głównym widokiem hodowli matek a zarządzaniem zasobami oraz oddzielenie formularzy i list zasobów od zarządzania seriami matek.

## Requirements

### Requirement: Nawigacja do zarządzania zasobami z widoku Hodowli matek
W nagłówku głównego widoku **Hodowla matek** przycisk **„Ustawienia”** po prawej stronie MUST zostać usunięty, a w jego miejsce MUST pojawić się przycisk/akcja **„Zasoby”** otwierająca widok zarządzania zasobami.

#### Scenario: Zamiana przycisku Ustawienia na Zasoby
- **WHEN** użytkownik otwiera główny widok **Hodowla matek**
- **THEN** w prawym górnym rogu nagłówka przycisk „Ustawienia” nie jest wyświetlany
- **AND** w prawym górnym rogu nagłówka widoczny jest przycisk „Zasoby”
- **AND** kliknięcie przycisku „Zasoby” przenosi użytkownika do widoku zarządzania zasobami

#### Scenario: Powrót z widoku zarządzania zasobami do Hodowli matek
- **WHEN** użytkownik znajduje się w widoku zarządzania zasobami i kliknie akcję powrotu
- **THEN** wraca do głównego widoku **Hodowla matek**, a wprowadzone wcześniej zmiany w zasobach są zachowane

---

### Requirement: Cztery zakładki w widoku Zarządzanie zasobami
Widok **Zarządzanie zasobami** SHALL składać się z czterech zakładek zamiast kolejnych zwijanych sekcji:
1. **Matki reproduktorki** (domyślna)
2. **Startery**
3. **Finishery**
4. **Ramki hodowlane**

Pasek zakładek SHALL być wyświetlany nad treścią i SHALL działać analogicznie do paska podwidoków w widoku **Hodowla matek** („Lista serii”, „Kalendarz prac” itd.): dokładnie jedna zakładka jest aktywna, a pod paskiem renderowana jest wyłącznie treść aktywnej zakładki.

#### Scenario: Pasek czterech zakładek i domyślna zakładka
- **WHEN** użytkownik otwiera widok **Zarządzanie zasobami**
- **THEN** widzi cztery zakładki w kolejności: „Matki reproduktorki”, „Startery”, „Finishery”, „Ramki hodowlane”
- **AND** aktywna jest zakładka „Matki reproduktorki”
- **AND** nie widzi żadnych zwijanych nagłówków sekcji ani chevronów

#### Scenario: Przełączanie zakładek
- **WHEN** użytkownik klika zakładkę „Startery”, „Finishery” lub „Ramki hodowlane”
- **THEN** wybrana zakładka staje się aktywna
- **AND** wyświetlana jest wyłącznie treść tej zakładki (jej formularz i lista)
- **AND** treść pozostałych zakładek nie jest renderowana

#### Scenario: Etykiety zakładek z licznikami
- **WHEN** użytkownik wyświetla pasek zakładek
- **THEN** każda zakładka zawiera nazwę typu zasobu oraz licznik aktualnej liczby pozycji tego typu
- **AND** liczniki aktualizują się po dodaniu lub usunięciu zasobu

#### Scenario: Brak zwijania i przełączania przez ustawienia
- **WHEN** użytkownik korzysta z widoku **Zarządzanie zasobami**
- **THEN** widok nie używa przycisków ani stanu zwijanych sekcji (`ToggleSettingsSection`, `expandedSettingsSections`)
- **AND** po aktywacji zakładki jej formularz i lista są widoczne od razu, bez konieczności rozwijania

#### Scenario: Powrót ze szczegółów zasobu do aktywnej zakładki
- **WHEN** użytkownik otworzy szczegóły zasobu z wybranej zakładki i kliknie akcję powrotu „← Zasoby”
- **THEN** wraca do widoku **Zarządzanie zasobami** z nadal aktywną tą samą zakładką

#### Scenario: Stan zakładki jest sesyjny
- **WHEN** użytkownik przełącza zakładki, a następnie ponownie uruchamia aplikację
- **THEN** przełączanie zakładek nie zapisuje danych do Firestore ani `localStorage`
- **AND** po ponownym uruchomieniu aplikacji domyślnie aktywna jest zakładka „Matki reproduktorki”

#### Scenario: Dostępność, tryb ciemny i wąski ekran
- **WHEN** użytkownik porusza się po pasku zakładek klawiaturą lub otwiera widok na ekranie 375 px w trybie jasnym i ciemnym
- **THEN** zakładki mają poprawny stan `aria-pressed`/`aria-selected`, widoczny fokus i cele dotykowe co najmniej 44 px
- **AND** pasek zawija się bez poziomego przewijania, a aktywna zakładka jest wyraźnie wyróżniona w obu motywach

---

### Requirement: Zarządzanie listą matek reproduktorek
W zakładce **Matki reproduktorki** użytkownik MUST móc wyświetlać listę reproduktorek oraz dodawać, edytować i usuwać pozycje. Każda matka reproduktorka MUST posiadać następujące pola:
- **numer ula**
- **rasa i linia** (np. `car. Galicja` lub `cau. M`, powiązane z listą linii zdefiniowaną w ustawieniach pasieki)
- **kolor opalitka**
- **numer na opalitku**

#### Scenario: Dodanie matki reproduktorki
- **WHEN** użytkownik w zakładce „Matki reproduktorki” wypełni numer ula, wybierze/poda rasę i linię (zgodnie z listą linii w ustawieniach, np. `car. Galicja`), wybierze kolor opalitka oraz wpisze numer na opalitku i zatwierdzi zapis
- **THEN** nowa matka reproduktorka zostaje dodana do listy w zakładce „Matki reproduktorki” oraz zapisana w danych użytkownika

#### Scenario: Edycja matki reproduktorki
- **WHEN** użytkownik wybierze akcję edycji przy istniejącej matce reproduktorce, zmodyfikuje dowolne pole (numer ula, rasa i linia, kolor opalitka, numer na opalitku) i zapisze zmiany
- **THEN** zaktualizowane dane matki reproduktorki są widoczne na liście oraz utrwalone

#### Scenario: Usunięcie matki reproduktorki
- **WHEN** użytkownik wybierze akcję usunięcia przy matce reproduktorce (i potwierdzi operację, jeśli wymagane)
- **THEN** wybrana matka reproduktorka zostaje usunięta z listy oraz z zapisanych danych użytkownika

---

### Requirement: Zarządzanie listami starterów i finisherów
W zakładkach **Startery** oraz **Finishery** użytkownik MUST móc przeglądać listy zasobów oraz dodawać, edytować i usuwać elementy. Każdy element w zakładce **Startery** oraz w zakładce **Finishery** MUST zawierać:
- **numer ula**

#### Scenario: Dodanie, edycja i usunięcie startera
- **WHEN** użytkownik w zakładce „Startery” doda pozycję z podanym numerem ula, następnie wyedytuje jej numer ula, a później ją usunie
- **THEN** lista starterów aktualizuje się po każdej z tych operacji i utrwala zmiany
- **AND** gdy lista starterów jest pusta, wyświetlany jest czytelny komunikat o braku zasobów

#### Scenario: Dodanie, edycja i usunięcie finishera
- **WHEN** użytkownik w zakładce „Finishery” doda pozycję z podanym numerem ula, następnie wyedytuje jej numer ula, a później ją usunie
- **THEN** lista finisherów aktualizuje się po każdej z tych operacji i utrwala zmiany
- **AND** gdy lista finisherów jest pusta, wyświetlany jest czytelny komunikat o braku zasobów

---

### Requirement: Spójna stylizacja w Tailwind CSS i wsparcie trybu ciemnego
Nagłówek widoku **Hodowla matek** oraz widok **Zarządzanie zasobami** MUST być ostylowane przy użyciu **Tailwind CSS** z zachowaniem spójności wizualnej z resztą aplikacji, czytelnego układu kartowego, wygodnych obszarów dotykowych oraz pełnego wsparcia dla trybu jasnego i ciemnego (`dark:`).

#### Scenario: Czytelność kart, formularzy i akcji w trybie jasnym i ciemnym
- **WHEN** użytkownik korzysta z widoku „Zarządzanie zasobami” w trybie jasnym lub ciemnym
- **THEN** pasek zakładek ma czytelny, wyróżniony stan aktywnej zakładki, a każda zakładka zawiera swój formularz dodawania/edycji wizualnie oddzielony od listy rekordów
- **AND** przyciski „Edytuj” i „Usuń” oraz akcje zapisu i anulowania są wyraźnie rozróżnione

### Requirement: Główny widok Hodowli matek
Główny widok **Hodowla matek** MUST służyć do zarządzania seriami matek (dodawanie, edycja oraz usuwanie serii), natomiast dodawanie, edycja i usuwanie zasobów (matki reproduktorki, startery, finishery) MUST być przeniesione do widoku **Zarządzanie zasobami**.

#### Scenario: Zarządzanie seriami matek na głównym widoku
- **WHEN** użytkownik przegląda główny widok **Hodowla matek**
- **THEN** widzi sekcję/listę serii matek z możliwością dodawania, edycji i usuwania poszczególnych serii
- **AND** formularze oraz listy zasobów (reproduktorek, starterów, finisherów) nie zaśmiecają głównego widoku hodowli matek
