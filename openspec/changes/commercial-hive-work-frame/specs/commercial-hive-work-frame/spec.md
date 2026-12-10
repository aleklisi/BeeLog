# Spec: Ramka pracy w uliach towarowych

## Purpose
Wsparcie cyklu ramki pracy wyłącznie w uliach towarowych: oznacza, które ule jej używają, podpowiada kolejną sekcję (1, 2, 3) do wycięcia i zapisuje każde wycięcie w historii ula jako notatkę z tagiem „Ramka pracy”.

## ADDED Requirements

### Requirement: Flaga „Używa ramki pracy” w ustawieniach ula towarowego
Aplikacja SHALL w sekcji „Ustawienia” karty ula towarowego udostępniać checkbox „Używa ramki pracy” zapisywany per ul. Funkcja SHALL dotyczyć wyłącznie uli towarowych i domyślnie być wyłączona.

#### Scenario: Checkbox w ustawieniach ula towarowego
- **WHEN** użytkownik rozwinie sekcję „Ustawienia” w karcie ula towarowego
- **THEN** widzi checkbox „Używa ramki pracy” odpowiadający temu ulowi
- **AND** zaznaczenie lub odznaczenie zapisuje wartość wyłącznie dla tego ula

#### Scenario: Domyślnie wyłączona dla istniejących uli
- **WHEN** ul towarowy nie ma zapisanego pola ramki pracy (dane sprzed funkcji)
- **THEN** checkbox jest odznaczony i panel ramki pracy jest ukryty

#### Scenario: Brak funkcji w ulikach weselnych
- **WHEN** użytkownik otwiera szczegóły ulika weselnego
- **THEN** nie widzi checkboxa „Używa ramki pracy” ani panelu ramki pracy

#### Scenario: Wyłączenie zachowuje dane
- **WHEN** użytkownik odznaczy „Używa ramki pracy” po wcześniejszych wycięciach
- **THEN** panel znika, ale zapisane wycięcia i notatki z tagiem pozostają w historii ula
- **AND** ponowne zaznaczenie przywraca panel z kolejną sekcją wynikającą z ostatniego wycięcia

### Requirement: Podpowiedź kolejnej sekcji w cyklu 1, 2, 3
Gdy ramka pracy jest włączona, aplikacja SHALL podpowiadać kolejną sekcję do wycięcia w stałym cyklu 1, 2, 3, 1, … wynikającym z ostatnio wyciętej sekcji.

#### Scenario: Pierwsza sekcja to 1
- **WHEN** ul używa ramki pracy i nie wycięto jeszcze żadnej sekcji
- **THEN** podpowiedź wskazuje sekcję 1

#### Scenario: Kolejne sekcje po wycięciu
- **WHEN** ostatnio wycięto sekcję 1
- **THEN** podpowiedź wskazuje sekcję 2
- **WHEN** ostatnio wycięto sekcję 2
- **THEN** podpowiedź wskazuje sekcję 3
- **WHEN** ostatnio wycięto sekcję 3
- **THEN** podpowiedź ponownie wskazuje sekcję 1

#### Scenario: Ręczny wybór innej sekcji
- **WHEN** użytkownik wybierze do wycięcia sekcję inną niż podpowiadana
- **THEN** wycięcie dotyczy wybranej sekcji
- **AND** kolejna podpowiedź wynika z faktycznie wyciętej sekcji

### Requirement: Panel wycięcia sekcji ramki pracy
Dla ula z włączoną ramką pracy aplikacja SHALL pokazywać panel z podpowiedzią sekcji, datą wycięcia i przyciskiem wycięcia. Panel SHALL być dostępny bez rozwijania sekcji „Ustawienia”.

#### Scenario: Panel widoczny tylko przy włączonej ramce
- **WHEN** ul ma zaznaczone „Używa ramki pracy”
- **THEN** karta ula pokazuje panel „Ramka pracy” z kolejną sekcją, polem daty i przyciskiem wycięcia
- **WHEN** ul nie ma zaznaczonej ramki pracy
- **THEN** panel „Ramka pracy” nie jest wyświetlany

#### Scenario: Domyślna data wycięcia
- **WHEN** użytkownik otwiera panel ramki pracy
- **THEN** pole daty jest wypełnione dzisiejszą datą

#### Scenario: Walidacja daty wycięcia
- **WHEN** użytkownik próbuje zapisać wycięcie bez daty albo z datą przyszłą
- **THEN** zapis jest blokowany i użytkownik widzi komunikat o błędzie
- **AND** nie powstaje żadna notatka ani zmiana stanu ula

### Requirement: Wycięcie zapisywane jako notatka z tagiem „Ramka pracy”
Każde wycięcie SHALL dodawać do historii ula zwykłą notatkę zawierającą numer wyciętej sekcji i datę wycięcia oraz tag „Ramka pracy” widoczny na liście notatek.

#### Scenario: Notatka po wycięciu sekcji
- **WHEN** użytkownik zapisuje wycięcie sekcji 2 z datą 2026-06-15
- **THEN** w historii ula pojawia się notatka informująca o wycięciu sekcji 2 z datą 2026-06-15
- **AND** notatka ma tag „Ramka pracy”

#### Scenario: Stabilny format danych w notatce
- **WHEN** aplikacja tworzy notatkę z wycięcia
- **THEN** tekst notatki zawiera stabilne klucze `[SEKCJA]` z numerem sekcji i `[DATA]` z datą wycięcia
- **AND** znacznik czasu notatki odpowiada chwili zapisu

#### Scenario: Wycięcie aktualizuje podpowiedź następnej sekcji
- **WHEN** użytkownik wytnie podpowiadaną sekcję 1
- **THEN** panel od razu podpowiada sekcję 2 jako kolejną do wycięcia
- **AND** data tego wycięcia jest zapamiętana jako data ostatniego wycięcia

#### Scenario: Błąd zapisu nie zmienia stanu
- **WHEN** zapis notatki wycięcia się nie powiedzie
- **THEN** podpowiedź kolejnej sekcji i data ostatniego wycięcia pozostają bez zmian
- **AND** wpisane dane formularza są zachowane do ponownej próby

#### Scenario: Usunięcie notatki nie cofa cyklu
- **WHEN** użytkownik usunie notatkę wycięcia z historii ula
- **THEN** podpowiedź kolejnej sekcji i data ostatniego wycięcia pozostają bez zmian

### Requirement: Data odniesienia przed pierwszym wycięciem
Przed pierwszym wycięciem aplikacja SHALL pamiętać datę włączenia ramki pracy dla ula, a po pierwszym wycięciu datę odniesienia SHALL zastępować data ostatniego wycięcia.

#### Scenario: Data włączenia przy pierwszym włączeniu
- **WHEN** użytkownik pierwszy raz zaznacza „Używa ramki pracy” dla ula bez wcześniejszych wycięć
- **THEN** aplikacja zapamiętuje dzisiejszą datę jako datę włączenia ramki pracy

#### Scenario: Ostatnie wycięcie zastępuje datę włączenia
- **WHEN** zapisano pierwsze wycięcie sekcji
- **THEN** datą odniesienia dla kolejnych przypomnień jest data tego wycięcia, a nie data włączenia
