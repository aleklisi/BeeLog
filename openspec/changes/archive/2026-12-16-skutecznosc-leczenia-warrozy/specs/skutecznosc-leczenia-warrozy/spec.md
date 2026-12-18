# Spec: Skuteczność leczenia warrozy

## Purpose
Automatycznie wylicza skuteczność zabiegów leczenia warrozy na podstawie najbliższych istniejących pomiarów tej samej metody przed i po zabiegu oraz zaznacza zabiegi na wykresie monitorowania warrozy, bez ręcznego formularza pomiarów przed i po leczeniu.

## REMOVED Requirements

### Requirement: Dwa pomiary warrozy (przed i po zabiegu)
**Reason**: Zastąpione automatycznym dopasowaniem najbliższych istniejących pomiarów warrozy przed i po odnotowanym zabiegu zamiast osobnego formularza dwóch pomiarów.

### Requirement: Zabieg pomiędzy pomiarami
**Reason**: Kolejność rejestracji nie jest wymuszana przez dwuetapowy formularz pomiarów; skuteczność wyliczana jest względem daty lub okresu odnotowanego zabiegu.

## ADDED Requirements

### Requirement: Brak formularza dwóch pomiarów przed i po leczeniu
Zakładka „Monitorowanie warrozy” w karcie ula towarowego SHALL NOT zawierać osobnych formularzy do ręcznego rejestrowania pomiaru „przed zabiegiem” i „po zabiegu” ani blokować zapisu zwykłego pomiaru warrozy kolejnością etapów. Istniejące notatki historyczne `[BeeLog warroza v1]` z linią `[LECZENIE]` SHALL nadal być odczytywane jako zwykłe pomiary warrozy.

#### Scenario: Widok zakładki Monitorowanie warrozy bez formularza dwóch pomiarów
- **GIVEN** ul towarowy ma włączone monitorowanie warrozy
- **WHEN** użytkownik otworzy zakładkę „Monitorowanie warrozy” w karcie ula
- **THEN** nie widzi formularza „Pomiar przed zabiegiem” ani „Pomiar po zabiegu”
- **AND** widzi standardowy formularz dodawania pomiaru warrozy

#### Scenario: Zgodność wsteczna historycznych notatek z linią LECZENIE
- **GIVEN** ul ma zapisaną wcześniejszą notatkę `[BeeLog warroza v1]` zawierającą linię `[LECZENIE] przed` lub `[LECZENIE] po`
- **WHEN** aplikacja wczytuje pomiary warrozy ula
- **THEN** notatka jest traktowana jako pełnoprawny pomiar warrozy swojej metody i daty

### Requirement: Automatyczny dobór najbliższych pomiarów tej samej metody przed i po zabiegu
Dla każdego odnotowanego zabiegu leczenia warrozy aplikacja SHALL wyznaczać skuteczność ula na podstawie najbliższego istniejącego pomiaru **przed** zabiegiem oraz najbliższego istniejącego pomiaru **po** zabiegu, przy czym oba pomiary pary SHALL być wykonane **tą samą metodą**. Zabieg jednodniowy SHALL porównywać pomiary przed i po dniu zabiegu, a zabieg okresowy SHALL porównywać pomiary przed datą rozpoczęcia i po dacie zakończenia.

#### Scenario: Zabieg jednodniowy z najbliższymi pomiarami tej samej metody
- **GIVEN** ul ma pomiar `osyp` z dnia 1 maja (wynik `10`), pomiar `osyp` z dnia 5 maja (wynik `12`), zabieg jednodniowy w dniu 10 maja oraz pomiary `osyp` z dnia 15 maja (wynik `3`) i 25 maja (wynik `2`)
- **WHEN** aplikacja wylicza skuteczność tego zabiegu
- **THEN** wybiera jako pomiar przed zabiegiem najbliższy pomiar z 5 maja (`12`), a jako pomiar po zabiegu najbliższy pomiar z 15 maja (`3`)
- **AND** wylicza skuteczność leczenia równą `75%`

#### Scenario: Zabieg wielodniowy (np. paski) z okresem trwania
- **GIVEN** ul ma pomiar `osyp` przed rozpoczęciem leczenia (np. 1 sierpnia, wynik `20`), zabieg trwający od 5 sierpnia do 16 września oraz pomiar `osyp` po zakończeniu leczenia (np. 20 września, wynik `2`)
- **WHEN** aplikacja wylicza skuteczność tego zabiegu
- **THEN** wybiera najbliższy pomiar przed 5 sierpnia (`20`) oraz najbliższy pomiar po 16 września (`2`)
- **AND** wylicza skuteczność leczenia równą `90%`

#### Scenario: Pomiary wykonano różnymi metodami
- **GIVEN** przed zabiegiem ul ma wyłącznie pomiar metodą `osyp`, a po zabiegu wyłącznie pomiar metodą `na100pszczol`
- **WHEN** aplikacja wylicza skuteczność tego zabiegu
- **THEN** nie łączy pomiarów różnych metod w jedną parę
- **AND** informuje o braku pary pomiarów tej samej metody do wyliczenia skuteczności

#### Scenario: Brak pomiaru przed lub po zabiegu
- **GIVEN** dla zabiegu istnieje pomiar przed zabiegiem, ale nie ma jeszcze pomiaru tej samej metody po zabiegu (albo odwrotnie)
- **WHEN** aplikacja prezentuje wynik skuteczności tego zabiegu
- **THEN** nie wylicza wartości procentowej i informuje o brakującym pomiarze przed lub po zabiegu

#### Scenario: Pomiar przed zabiegiem równy zero
- **GIVEN** najbliższy pomiar przed zabiegiem ma wynik `0`, a pomiar po zabiegu ma wynik `0`
- **WHEN** aplikacja próbuje wyliczyć skuteczność
- **THEN** nie wykonuje dzielenia przez zero i informuje, że skuteczność nie może zostać wyliczona przy wyniku początkowym równym `0`

### Requirement: Ścisłe granice dat pomiarów przed i po zabiegu
Pomiar „przed” SHALL mieć datę ściśle wcześniejszą niż data rozpoczęcia zabiegu, a pomiar „po” SHALL mieć datę ściśle późniejszą niż data zakończenia zabiegu. Pomiary w dniu rozpoczęcia/zakończenia lub w trakcie trwania zabiegu wielodniowego SHALL NOT być używane do wyliczenia skuteczności.

#### Scenario: Pomiary w dniu zabiegu i w trakcie trwania zabiegu są pomijane
- **GIVEN** ul ma pomiar przed i po zabiegu oraz dodatkowe pomiary w dniu rozpoczęcia/zakończenia i w trakcie trwania zabiegu wielodniowego
- **WHEN** aplikacja wylicza skuteczność tego zabiegu
- **THEN** wybiera wyłącznie pomiary ściśle przed rozpoczęciem i ściśle po zakończeniu
- **AND** pomiary w dniu rozpoczęcia/zakończenia lub w trakcie zabiegu nie wpływają na wynik

### Requirement: Wybór pary pomiarów przy dostępności obu metod
Jeżeli istnieją ważne pary pomiarów przed i po zabiegu dla obu metod (`osyp` i `na100pszczol`), aplikacja SHALL wybrać parę o najmniejszej łącznej odległości czasowej od zabiegu; przy remisie SHALL wybrać parę metody `osyp`.

#### Scenario: Obie metody mają ważne pary — wybierana jest najbliższa para
- **GIVEN** ul ma ważne pary pomiarów przed i po zabiegu dla obu metod `osyp` i `na100pszczol`
- **WHEN** aplikacja wylicza skuteczność tego zabiegu
- **THEN** wybiera parę o mniejszej łącznej odległości czasowej od zabiegu
- **AND** przy remisie wybiera parę metody `osyp`

### Requirement: Zaznaczenie zabiegów leczenia na wykresie monitorowania warrozy
Wykres monitorowania warrozy (`varroa-monitoring`) SHALL zaznaczać na osi czasu odnotowane zabiegi leczenia warrozy widoczne w wybranym zakresie dat: zabiegi jednodniowe jako wyraźny znacznik w dacie zabiegu oraz zabiegi wielodniowe jako wyróżniony przedział od daty rozpoczęcia do daty zakończenia.

#### Scenario: Zabieg jednodniowy na wykresie warrozy
- **GIVEN** w widocznym zakresie dat wykresu pasieki znajduje się jednodniowy zabieg leczenia (np. sublimacja w dniu 10 maja)
- **WHEN** użytkownik otworzy podwidok „Monitorowanie warrozy”
- **THEN** na wykresie w dniu 10 maja widoczne jest oznaczenie zabiegu

#### Scenario: Zabieg wielodniowy na wykresie warrozy
- **GIVEN** w widocznym zakresie dat wykresu znajduje się zabieg trwający od 5 sierpnia do 16 września
- **WHEN** użytkownik otworzy podwidok „Monitorowanie warrozy”
- **THEN** na wykresie widoczny jest wyróżniony przedział czasowy od 5 sierpnia do 16 września odpowiadający temu zabiegowi

#### Scenario: Zabiegi poza zakresem filtra dat
- **GIVEN** zabieg odbył się poza wybranym przez użytkownika zakresem dat „Od”–„Do”
- **WHEN** wykres jest rysowany dla tego zakresu
- **THEN** ten zabieg nie jest rysowany poza osią wykresu

### Requirement: Filtrowanie i legenda oznaczeń zabiegów na wykresie
W widoku wszystkich uli wykres SHALL pokazywać zabiegi wszystkich uli pasieki, a wybór ula w legendzie SHALL filtrować zabiegi do tego ula. Legenda SHALL opisywać oznaczenia zabiegów jednodniowych i okresowych, a kolory i etykiety SHALL obsługiwać tryb jasny/ciemny oraz języki PL/EN.

#### Scenario: Wybór ula i legenda oznaczeń zabiegów
- **GIVEN** pasieka ma zabiegi w co najmniej dwóch ulach w widocznym zakresie dat
- **WHEN** użytkownik wybierze jeden ul w legendzie
- **THEN** wykres pokazuje tylko zabiegi wybranego ula
- **AND** legenda wyjaśnia oznaczenia zabiegów jednodniowych i okresowych w języku PL lub EN i odpowiednim trybie jasnym/ciemnym
