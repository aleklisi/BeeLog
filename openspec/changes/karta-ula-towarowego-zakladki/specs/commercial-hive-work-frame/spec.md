# commercial-hive-work-frame

## MODIFIED Requirements

### Requirement: Flaga „Używa ramki pracy” w ustawieniach ula towarowego
Aplikacja SHALL w zakładce „Ustawienia” karty ula towarowego udostępniać checkbox „Używa ramki pracy” zapisywany per ul, jako pierwszą kontrolkę od góry. Funkcja SHALL dotyczyć wyłącznie uli towarowych i domyślnie być wyłączona.

#### Scenario: Checkbox w ustawieniach ula towarowego
- **WHEN** użytkownik otworzy zakładkę „Ustawienia” w karcie ula towarowego
- **THEN** widzi checkbox „Używa ramki pracy” odpowiadający temu ulowi
- **AND** zaznaczenie lub odznaczenie zapisuje wartość wyłącznie dla tego ula

#### Scenario: Domyślnie wyłączona dla istniejących uli
- **WHEN** ul towarowy nie ma zapisanego pola ramki pracy (dane sprzed funkcji)
- **THEN** checkbox jest odznaczony i zakładka „Ramka pracy” jest ukryta

#### Scenario: Brak funkcji w ulikach weselnych
- **WHEN** użytkownik otwiera szczegóły ulika weselnego
- **THEN** nie widzi checkboxa „Używa ramki pracy” ani zakładki ramki pracy

#### Scenario: Wyłączenie zachowuje dane
- **WHEN** użytkownik odznaczy „Używa ramki pracy” po wcześniejszych wycięciach
- **THEN** zakładka „Ramka pracy” znika, ale zapisane wycięcia i notatki z tagiem pozostają w historii ula
- **AND** ponowne zaznaczenie przywraca zakładkę z kolejną sekcją wynikającą z ostatniego wycięcia

### Requirement: Panel wycięcia sekcji ramki pracy
Dla ula z włączoną ramką pracy aplikacja SHALL pokazywać panel z podpowiedzią sekcji, datą wycięcia i przyciskiem wycięcia jako treść zakładki „Ramka pracy”, dostępną bez otwierania zakładki „Ustawienia”.

#### Scenario: Panel widoczny tylko przy włączonej ramce
- **WHEN** ul ma zaznaczone „Używa ramki pracy”
- **THEN** karta ula pokazuje zakładkę „Ramka pracy” z panelem wycięcia: kolejną sekcją, polem daty i przyciskiem wycięcia
- **WHEN** ul nie ma zaznaczonej ramki pracy
- **THEN** zakładka „Ramka pracy” ani jej panel nie są wyświetlane

#### Scenario: Domyślna data wycięcia
- **WHEN** użytkownik otworzy zakładkę „Ramka pracy”
- **THEN** pole daty jest wypełnione dzisiejszą datą

#### Scenario: Walidacja daty wycięcia
- **WHEN** użytkownik próbuje zapisać wycięcie bez daty albo z datą przyszłą
- **THEN** zapis jest blokowany i użytkownik widzi komunikat o błędzie
- **AND** nie powstaje żadna notatka ani zmiana stanu ula

### Requirement: Wycięcie zapisywane jako notatka z tagiem „Ramka pracy”
Każde wycięcie SHALL dodawać do historii ula zwykłą notatkę zawierającą numer wyciętej sekcji i datę wycięcia, tag „Ramka pracy” widoczny na liście notatek oraz pole pomocnicze `workFrameCut == true`.

#### Scenario: Notatka po wycięciu sekcji
- **WHEN** użytkownik zapisuje wycięcie sekcji 2 z datą 2026-06-15
- **THEN** w historii ula pojawia się notatka informująca o wycięciu sekcji 2 z datą 2026-06-15
- **AND** notatka ma tag „Ramka pracy” i pole `workFrameCut == true`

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
