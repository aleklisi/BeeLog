# Spec Delta: Monitorowanie warrozy — progi bezpieczeństwa i alarmowe

## ADDED Requirements

### Requirement: Monthly thresholds per measurement method
Ustawienia użytkownika SHALL przechowywać progi porażenia warrozy w `users/{uid}.varroaThresholds` jako cztery listy po dziewięć wartości (`osyp.safe`, `osyp.alarm`, `na100pszczol.safe`, `na100pszczol.alarm`) w kolejności marzec–listopad. Progi SHALL być globalne dla wszystkich pasieczysk i wyrażone w jednostce swojej metody. Brak pola albo nieprawidłowa wartość SHALL oznaczać wartość domyślną, a odczyt SHALL NOT wymagać migracji.

#### Scenario: Default thresholds for a new user
- **WHEN** użytkownik nie ma zapisanego pola `varroaThresholds`
- **THEN** aplikacja używa domyślnych progów z tabeli poniżej
- **AND** nie wykonuje zapisu do Firestore

| Miesiąc | Osyp bezpieczny | Osyp alarmowy | Test pudrowy bezpieczny | Test pudrowy alarmowy |
|---------|-----------------|---------------|-------------------------|-----------------------|
| Marzec  | 0,5 | 1 | 1 | 1 |
| Kwiecień| 0,5 | 1 | 1 | 1 |
| Maj     | 0,5 | 1 | 1 | 1 |
| Czerwiec| 2   | 3 | 2 | 3 |
| Lipiec  | 2   | 3 | 2 | 3 |
| Sierpień| 2   | 3 | 2 | 3 |
| Wrzesień| 0,5 | 1 | 1 | 2 |
| Październik | 0,5 | 1 | 1 | 2 |
| Listopad| 0,5 | 1 | 1 | 2 |

#### Scenario: Legacy or damaged threshold data
- **GIVEN** zapisane progi mają brakujący miesiąc, brakujący poziom, wartość ujemną albo tekst zamiast liczby
- **WHEN** aplikacja wczytuje ustawienia użytkownika
- **THEN** brakujące i nieprawidłowe wartości są zastępowane domyślnymi dla tego miesiąca i poziomu
- **AND** pozostałe, poprawne wartości są zachowane

#### Scenario: Thresholds are independent per method
- **GIVEN** użytkownik zmienił progi `osyp` i pozostawił progi `na100pszczol` bez zmian
- **WHEN** pasieka używa metody `na100pszczol`
- **THEN** wykres używa progów `na100pszczol` w jednostce `%`
- **AND** zmiany progów `osyp` nie zmieniają wartości progów `na100pszczol`

#### Scenario: Thresholds are not converted between methods
- **WHEN** użytkownik zmieni metodę pasieki z `osyp` na `na100pszczol`
- **THEN** aplikacja używa progów `na100pszczol` bez przeliczania wartości `osyp`
- **AND** nie modyfikuje zapisanych progów żadnej metody

### Requirement: Threshold curve and risk zones on the chart
Wykres monitorowania warrozy SHALL rysować wyłącznie progi metody bieżącej pasieki jako dwie linie łamane (progu bezpieczeństwa i progu alarmowego) oraz trzy zacieniowane strefy: jasnozieloną poniżej progu bezpieczeństwa, żółtą między progami i czerwoną powyżej progu alarmowego. Linie SHALL być interpolowane liniowo między wartościami kolejnych miesięcy i SHALL powtarzać się w każdym roku widocznego zakresu osi X.

#### Scenario: Threshold lines for the apiary method
- **GIVEN** pasieka używa metody `osyp` i ma zapisane progi `osyp`
- **WHEN** użytkownik otworzy podwidok „Monitorowanie warrozy”
- **THEN** wykres pokazuje zieloną linię progu bezpieczeństwa i czerwoną linię progu alarmowego
- **AND** progi `na100pszczol` nie są rysowane

#### Scenario: Linear interpolation between month values
- **GIVEN** próg bezpieczeństwa dla czerwca wynosi `2`, a dla lipca `1`
- **WHEN** wykres rysuje próg w tym zakresie
- **THEN** 1 czerwca linia ma wartość `2`, a 1 lipca `1`
- **AND** w połowie czerwca linia ma wartość około `1,5` (odcinek łączy obie wartości)

#### Scenario: Value extended before March and after November
- **GIVEN** próg marcowy wynosi `1`, a listopadowy `0,5`
- **WHEN** wykres rysuje progi w styczniu, lutym i grudniu
- **THEN** od 1 stycznia do 1 marca linia ma stałą wartość `1`
- **AND** od 1 listopada do 31 grudnia linia ma stałą wartość `0,5`

#### Scenario: Risk zones colors
- **GIVEN** próg bezpieczeństwa wynosi `1`, a alarmowy `3`
- **WHEN** wykres rysuje strefy
- **THEN** obszar poniżej linii progu bezpieczeństwa ma jasnozielone, lekko zacieniowane tło
- **AND** obszar między linią progu bezpieczeństwa i alarmowego ma żółte tło
- **AND** obszar powyżej linii progu alarmowego ma czerwone tło

#### Scenario: Equal safe and alarm thresholds
- **GIVEN** próg bezpieczeństwa i alarmowy mają tę samą wartość dla danego miesiąca
- **WHEN** wykres rysuje progi
- **THEN** strefa żółta nie jest rysowana
- **AND** strefa czerwona zaczyna się od tej wartości

#### Scenario: Year boundary
- **GIVEN** zakres osi X przechodzi z grudnia jednego roku w styczeń następnego
- **WHEN** wykres rysuje progi
- **THEN** do 31 grudnia obowiązuje wartość listopadowa starego roku
- **AND** od 1 stycznia obowiązuje wartość marcowa nowego roku

#### Scenario: Thresholds repeat for each year in range
- **GIVEN** zakres osi X obejmuje dwa kolejne lata
- **WHEN** wykres rysuje progi
- **THEN** linie i strefy powtarzają się w obu latach z tymi samymi wartościami miesięcznymi

### Requirement: Thresholds scale with the chart axis
Oś Y wykresu SHALL obejmować zarówno najwyższy widoczny pomiar, jak i najwyższy widoczny próg alarmowy, aby linie progowe nie były przycinane poza obszarem rysowania. Progi SHALL NOT być traktowane jak pomiary: SHALL NOT wpływać na trendy, czas podwojenia, tabelę danych, licznik pominiętych pomiarów ani wpisy legendy uli.

#### Scenario: Threshold above all measurements
- **GIVEN** najwyższy pomiar w zakresie wynosi `1`, a najwyższy próg alarmowy `3`
- **WHEN** wykres jest rysowany
- **THEN** oś Y sięga co najmniej `3`
- **AND** linia progu alarmowego jest w całości widoczna

#### Scenario: Thresholds do not affect trends
- **GIVEN** ul ma dwa pomiary i widoczne progi
- **WHEN** aplikacja liczy trend i czas podwojenia
- **THEN** wynik zależy wyłącznie od pomiarów ula
- **AND** tabela danych i legenda uli nie zawierają wierszy progów
- **AND** licznik pominiętych pomiarów nie zmienia się

### Requirement: Threshold legend and description
Legenda wykresu SHALL wyjaśniać progi: SHALL zawierać próbki linii „Bezpieczny próg porażenia” i „Próg alarmowy” oraz próbki kolorów stref „Strefa bezpieczna”, „Strefa ostrzegawcza” i „Strefa ryzyka”. Opis wykresu SHALL informować, że progi pochodzą z Ustawień i są wspólne dla wszystkich pasieczysk. Wpisy SHALL być widoczne tylko, gdy wykres ma dane.

#### Scenario: Threshold entries in the legend
- **GIVEN** wykres rysuje progi dla metody pasieki
- **WHEN** użytkownik otworzy podwidok monitorowania
- **THEN** legenda linii zawiera zieloną próbkę „Bezpieczny próg porażenia” i czerwoną próbkę „Próg alarmowy”
- **AND** legenda zawiera jasnozieloną, żółtą i czerwoną próbkę stref z podpisami „Strefa bezpieczna”, „Strefa ostrzegawcza” i „Strefa ryzyka”
- **AND** opis wykresu mówi, że progi są wspólne dla wszystkich pasieczysk i zmieniane w Ustawieniach

#### Scenario: Threshold entries hidden in the empty state
- **GIVEN** żaden ul nie ma pomiarów w bieżącej metodzie
- **WHEN** użytkownik otworzy podwidok monitorowania
- **THEN** widzi stan pusty
- **AND** legenda oraz wpisy progów nie są wyświetlane

#### Scenario: Legend follows the apiary method
- **WHEN** pasieka używa metody `na100pszczol`
- **THEN** legenda opisuje progi w jednostce `%`
- **AND** po zmianie metody na `osyp` jednostka w opisie zmienia się na „szt./dzień”

### Requirement: Threshold visibility in light and dark mode
Linie progowe i strefy tła SHALL być czytelne w trybie jasnym i ciemnym, SHALL mieć `aria-hidden` (są dekoracją) albo równoważny opis w tekście wykresu, a ich etykiety SHALL być przetłumaczone na polski i angielski.

#### Scenario: Dark mode contrast
- **GIVEN** włączony jest tryb ciemny
- **WHEN** wykres rysuje progi i strefy
- **THEN** linie i strefy mają czytelny kontrast względem tła i siatki
- **AND** tekst legendy i opisu jest czytelny

#### Scenario: English interface
- **GIVEN** aktywny jest język angielski
- **WHEN** użytkownik otworzy wykres monitorowania
- **THEN** podpisy progów i opis wykresu są po angielsku
