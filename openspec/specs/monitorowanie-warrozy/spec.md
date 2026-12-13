# monitorowanie-warrozy Specification

## Purpose
Umożliwia włączenie monitorowania warrozy w ustawieniach pasieczysk towarowych oraz wybór metody monitorowania (test pudrowy, naturalny osyp) osobno dla każdej pasieki towarowej — w oknie jej edycji oraz w sekcji „Monitorowanie warrozy” karty ula.

## Requirements

### Requirement: Włączenie monitorowania warrozy w ustawieniach pasieczysk towarowych
Aplikacja SHALL w sekcji „Pasieczyska towarowe” w Ustawieniach udostępniać tick „Włącz monitorowanie warrozy”. Metoda pomiaru SHALL być wspólna dla wszystkich uli pasieki towarowej, domyślnie `osyp`, i SHALL być edytowalna w oknie edycji pasieki towarowej oraz w sekcji „Monitorowanie warrozy” karty ula tej pasieki; dla pasieki weselnej (trutowiska) selektor metody SHALL NOT być pokazywany.

#### Scenario: Tick wyłączony domyślnie
- **WHEN** użytkownik otwiera Ustawienia i sekcję Pasieczyska towarowe
- **THEN** tick „Włącz monitorowanie warrozy” jest zaznaczony (wyłączony) i brak wybranej metody

#### Scenario: Włączenie monitorowania
- **WHEN** użytkownik zaznacza tick „Włącz monitorowanie warrozy”
- **THEN** wybór jest zapisywany w ustawieniach użytkownika (`enableVarroaMonitoring = true`)

#### Scenario: Wybór metody w edycji pasieki towarowej
- **WHEN** użytkownik otwiera okno edycji pasieki towarowej bez zapisanej metody
- **THEN** wybrana jest metoda „Naturalny osyp”
- **WHEN** użytkownik wybiera metodę „Test pudrowy” i zapisuje pasiekę
- **THEN** zapisana metoda pasieki to `na100pszczol`, a formularz pomiaru w karcie ula pokazuje pola testu pudrowego
- **WHEN** użytkownik edytuje pasiekę weselną
- **THEN** selektor metody pomiaru warrozy nie jest wyświetlany

#### Scenario: Wybór metody w karcie ula (rodziny)
- **WHEN** użytkownik otwiera sekcję „Monitorowanie warrozy” w karcie ula z włączonym monitorowaniem
- **THEN** widzi select „Metoda oceny porażenia warrozą rodziny” z opcjami „Naturalny osyp” i „Test pudrowy”
- **WHEN** użytkownik wybiera metodę „Test pudrowy”
- **THEN** metoda wspólna dla pasieki zapisuje się od razu jako `na100pszczol`, a formularz tego ula przełącza się na pola testu pudrowego

### Requirement: Metody monitorowania warrozy
Aplikacja SHALL wspierać na start dwie metody monitorowania warrozy: test pudrowy oraz naturalny osyp.

#### Scenario: Lista dostępnych metod
- **WHEN** użytkownik otwiera listę metod monitorowania warrozy
- **THEN** lista zawiera pozycje „Test pudrowy” oraz „Naturalny osyp”

### Requirement: Zakładka monitorowania warrozy w karcie ula
Aplikacja SHALL w karcie ula towarowego wyświetlać zwijaną sekcję „Monitorowanie warrozy” (analogiczną do sekcji „Ustawienia”), widoczną tylko gdy monitorowanie jest włączone globalnie i dla tego ula, a jej zawartość zależy od wybranej metody. Nowy pomiar SHALL zawsze dotyczyć otwartego ula — sekcja nie zawiera wyboru ula.

#### Scenario: Zakładka niewidoczna gdy wyłączone
- **WHEN** monitorowanie warrozy jest wyłączone globalnie albo dla tego ula
- **THEN** sekcja „Monitorowanie warrozy” nie jest wyświetlana w karcie ula

#### Scenario: Zakładka widoczna dla wybranej metody
- **WHEN** monitorowanie jest włączone i metoda to test pudrowy lub naturalny osyp
- **THEN** sekcja „Monitorowanie warrozy” jest wyświetlana z formularzem dostosowanym do metody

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

### Requirement: Wykres warrozy na pasieczysku agreguje wszystkie ule
Aplikacja SHALL w podwidoku „Monitorowanie warrozy” pasieki towarowej pokazywać wykres zbierający pomiary warrozy ze wszystkich uli tej pasieki, niezależnie od bieżącej flagi monitorowania ula. Podwidok SHALL NOT zawierać formularza nowego pomiaru — nowy pomiar dodaje się w karcie ula.

#### Scenario: Pomiar ula z wyłączoną flagą nadal na wykresie
- **WHEN** ul ma zapisane pomiary, ale jego flaga monitorowania jest wyłączona
- **THEN** wykres pasieki nadal rysuje punkty tego ula

#### Scenario: Brak formularza w podwidoku pasieki
- **WHEN** użytkownik otworzy podwidok „Monitorowanie warrozy”
- **THEN** widzi wykres bez formularza nowego pomiaru
- **AND** widzi informację, że pomiar dodaje się w karcie ula
