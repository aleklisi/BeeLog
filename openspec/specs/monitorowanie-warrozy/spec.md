# monitorowanie-warrozy Specification

## Purpose
Umożliwia włączenie i konfigurację monitorowania warrozy w ustawieniach pasieczysk towarowych, w tym wybór metody monitorowania (test pudrowy, naturalny osyp).

## Requirements

### Requirement: Włączenie monitorowania warrozy w ustawieniach pasieczysk towarowych
Aplikacja SHALL w sekcji „Pasieczyska towarowe” w Ustawieniach udostępniać tick „Włącz monitorowanie warrozy” oraz listę metod monitorowania warrozy.

#### Scenario: Tick wyłączony domyślnie
- **WHEN** użytkownik otwiera Ustawienia i sekcję Pasieczyska towarowe
- **THEN** tick „Włącz monitorowanie warrozy” jest zaznaczony (wyłączony) i brak wybranej metody

#### Scenario: Włączenie monitorowania i wybór metody
- **WHEN** użytkownik zaznacza tick „Włącz monitorowanie warrozy” i wybiera metodę z listy
- **THEN** wybór jest zapisywany w ustawieniach użytkownika (`enableVarroaMonitoring = true`, `varroaMonitoringMethod` = wybrana metoda)

### Requirement: Metody monitorowania warrozy
Aplikacja SHALL wspierać na start dwie metody monitorowania warrozy: test pudrowy oraz naturalny osyp.

#### Scenario: Lista dostępnych metod
- **WHEN** użytkownik otwiera listę metod monitorowania warrozy
- **THEN** lista zawiera pozycje „Test pudrowy” oraz „Naturalny osyp”

### Requirement: Zakładka monitorowania warrozy w karcie ula
Aplikacja SHALL w karcie ula towarowego (sekcja Ustawienia) wyświetlać nową zakładkę „Monitorowanie warrozy”, widoczną tylko gdy monitorowanie jest włączone, waarvan zawartość zależy od wybranej metody.

#### Scenario: Zakładka niewidoczna gdy wyłączone
- **WHEN** monitorowanie warrozy jest wyłączone
- **THEN** zakładka „Monitorowanie warrozy” nie jest wyświetlana w karcie ula

#### Scenario: Zakładka widoczna dla wybranej metody
- **WHEN** monitorowanie jest włączone i metoda to test pudrowy lub naturalny osyp
- **THEN** zakładka „Monitorowanie warrozy” jest wyświetlana z formularzem dostosowanym do metody

### Requirement: Formularz testu pudrowego
Dla metody test pudrowy zakładka SHALL zawierać formularz: data, liczba pszczół (300 sztuk / 85 ml lub 400 sztuk / 100 ml), liczba roztoczy, przycisk „Zapisz”.

#### Scenario: Zapis wyniku testu pudrowego
- **WHEN** użytkownik uzupełnia datę, wybiera liczbę pszczół, podaje liczbę roztoczy i klika Zapisz
- **THEN** aplikacja dodaje notatkę dla ula zawierającą metodę, datę, liczbę pszczół, liczbę roztoczy oraz obliczoną liczbę roztoczy na 100 pszczół

#### Scenario: Obliczenie roztoczy na 100 pszczół zaokrąglone w górę
- **WHEN** test pudrowy dla 300 pszczół i 5 roztoczy
- **THEN** roztoczy na 100 pszczół = ceiling(5 * 100 / 300) = 2
- **AND** wynik zapisany w notatce

- **WHEN** test pudrowy dla 400 pszczół i 7 roztoczy
- **THEN** roztoczy na 100 pszczół = ceiling(7 * 100 / 400) = 2
- **AND** wynik zapisany w notatce

### Requirement: Formularz naturalnego osypu warrozy
Dla metody naturalny osyp zakładka SHALL zawierać formularz: datę wsadzenia wkladki dennicowej, datę wyjęcia wkladki, liczbę roztoczy naliczonych na wkladce, przycisk „Zapisz”.

#### Scenario: Zapis wyniku naturalnego osypu
- **WHEN** użytkownik podaje datę wsadzenia wkladki, datę wyjęcia wkladki, liczbę roztoczy na wkladce i klika Zapisz
- **THEN** aplikacja dodaje notatkę dla ula zawierającą 3 dane wejściowe oraz obliczony osyp dzienny

#### Scenario: Obliczenie osypu dziennego
- **WHEN** naturalny osyp: 60 roztoczy na wkladce, pomiar trwa 5 dni
- **THEN** osyp dzienny = 60 / 5 = 12 i zapisany w notatce
- **AND** notatka zawiera daty wsadzenia i wyjęcia oraz liczbę roztoczy

#### Scenario: Walidacja dat naturalnego osypu
- **WHEN** data wyjęcia wkladki jest wcześniejsza niż data wsadzenia
- **THEN** zapis jest blokowany i użytkownik otrzymuje komunikat o błędzie

### Requirement: Zapis wyniku jako notatka ula
Aplikacja SHALL zapisywać wynik monitorowania warrozy jako zwykłą notatkę (`Note`) dla danego ula, używając istniejącego mechanizmu zapisu notatek.

#### Scenario: Notatka widoczna w karcie ula
- **WHEN** wynik monitorowania warrozy został zapisany
- **THEN** notatka pojawia się w liście notatek w karcie ula z timestampem
