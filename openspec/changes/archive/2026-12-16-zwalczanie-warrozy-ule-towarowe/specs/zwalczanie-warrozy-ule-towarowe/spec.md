# zwalczanie-warrozy-ule-towarowe Specification

## Purpose
Dodaje w karcie ula towarowego zakładkę „Zwalczanie Warrozy” z formularzem „Zabieg” pozwalającym wybrać jeden z czterech zabiegów leczniczych, wypełnić właściwe dla niego pola (datę lub zakres dat oraz opcjonalnie ilość środka) i zapisać zabieg jako notatkę ula z tagiem `leczenie`.

## ADDED Requirements

### Requirement: Zakładka „Zwalczanie Warrozy” w karcie ula towarowego
Karta ula towarowego SHALL zawsze zawierać na pasku zakładek zakładkę **„Zwalczanie Warrozy”** (EN: **„Varroa Treatment”**) w kolejności po zakładce „Monitorowanie warrozy” (gdy jest dostępna) i przed „Oceną” / „Poławianiem pyłku” / „Ustawieniami”. Po jej wybraniu pod paskiem zakładek SHALL być renderowany formularz **„Zabieg”**. Uliki weselne SHALL NOT zawierać tej zakładki.

#### Scenario: Otwarcie zakładki Zwalczanie Warrozy w ulu towarowym
- **WHEN** użytkownik otworzy kartę ula towarowego i kliknie zakładkę „Zwalczanie Warrozy”
- **THEN** zakładka staje się aktywna
- **AND** pod paskiem zakładek widoczny jest formularz „Zabieg”

#### Scenario: Brak zakładki w uliku weselnym
- **WHEN** użytkownik otworzy szczegóły ulika weselnego
- **THEN** widok nie wyświetla zakładki „Zwalczanie Warrozy”

### Requirement: Wybór rodzaju zabiegu i dynamiczne pola formularza „Zabieg”
Formularz „Zabieg” SHALL udostępniać 4 opcje: `Odymianie Apiwarolem` (data zabiegu), `Sublimacja kwasu szczawiowego` (data zabiegu, ilość w `g`), `Odparowywanie kwasu mrówkowego` (data od, data do, ilość w `ml`) oraz `Zastosowanie pasków` (data od, data do), pokazując wyłącznie pola wybranej opcji.

#### Scenario: Pola dla zabiegu Odymianie Apiwarolem
- **WHEN** użytkownik wybierze w formularzu „Zabieg” opcję „Odymianie Apiwarolem”
- **THEN** widoczne jest wyłącznie pole daty zabiegu
- **AND** pola zakresu „od/do” oraz ilości środka nie są wyświetlane

#### Scenario: Pola dla zabiegu Sublimacja kwasu szczawiowego
- **WHEN** użytkownik wybierze w formularzu „Zabieg” opcję „Sublimacja kwasu szczawiowego”
- **THEN** widoczne są pole daty zabiegu oraz pole ilości użytego środka z jednostką `g`
- **AND** pole daty końcowej nie jest wyświetlane

#### Scenario: Pola dla zabiegu Odparowywanie kwasu mrówkowego
- **WHEN** użytkownik wybierze w formularzu „Zabieg” opcję „Odparowywanie kwasu mrówkowego”
- **THEN** widoczne są pola „data od”, „data do” oraz pole ilości użytego środka z jednostką `ml`

#### Scenario: Pola dla zabiegu Zastosowanie pasków
- **WHEN** użytkownik wybierze w formularzu „Zabieg” opcję „Zastosowanie pasków”
- **THEN** widoczne są pola „data od” oraz „data do”
- **AND** pole ilości użytego środka nie jest wyświetlane

### Requirement: Walidacja formularza „Zabieg”
System SHALL walidować wymagane pola wybranego zabiegu przed zapisem notatki: poprawność formatu dat (`YYYY-MM-DD`, z dopuszczeniem dat przyszłych), warunek `data do >= data od` dla zabiegów okresowych oraz ilość środka `> 0` (akceptującą separator `.` lub `,`) dla sublimacji kwasu szczawiowego i odparowywania kwasu mrówkowego. Błędne dane SHALL blokować zapis i wyświetlać czytelny komunikat błędu.

#### Scenario: Próba zapisu bez wymaganych danych lub z ilością niedodatnią
- **WHEN** użytkownik wybierze „Sublimacja kwasu szczawiowego”, poda pustą lub niedodatnią ilość środka (np. `0` lub `-2`) i spróbuje zapisać formularz
- **THEN** formularz wyświetla komunikat błędu walidacji
- **AND** żadna notatka nie zostaje zapisana

#### Scenario: Data końcowa wcześniejsza niż data początkowa
- **WHEN** użytkownik wybierze „Zastosowanie pasków” albo „Odparowywanie kwasu mrówkowego” i poda `data do` wcześniejszą niż `data od`
- **THEN** formularz wyświetla komunikat błędu walidacji przy zakresie dat
- **AND** żadna notatka nie zostaje zapisana

#### Scenario: Zapis zabiegu okresowego z przyszłą datą zakończenia
- **WHEN** użytkownik wybierze „Zastosowanie pasków”, poda dzisiejszą `data od` oraz przyszłą `data do` i zapisze formularz
- **THEN** walidacja przechodzi pomyślnie i notatka zostaje zapisana

### Requirement: Zapis zabiegu jako notatki z tagiem `leczenie` i historia w zakładce
Po zatwierdzeniu poprawnego formularza „Zabieg” system SHALL zapisać w `hives/{hiveId}/notes` notatkę z markerem `[BeeLog leczenie v1]`, polem `varroaTreatment == true`, danymi zabiegu (nazwa, data lub `od`–`do`, opcjonalnie ilość) i tagiem `leczenie`. Pod formularzem zakładka SHALL wyświetlać odfiltrowaną listę zapisanych zabiegów (ze stanami ładowania, błędu i pustym).

#### Scenario: Zapis zabiegu Odymianie Apiwarolem jako notatki
- **WHEN** użytkownik wybierze „Odymianie Apiwarolem”, poda datę zabiegu i zapisze formularz
- **THEN** w `hives/{hiveId}/notes` powstaje notatka z markerem `[BeeLog leczenie v1]`, polem `varroaTreatment == true`, nazwą zabiegu, podaną datą oraz tagiem `leczenie`
- **AND** notatka pojawia się na odfiltrowanej liście w zakładce „Zwalczanie Warrozy” oraz na głównej liście notatek z niebieskim chipem „Leczenie”

#### Scenario: Zapis zabiegu Odparowywanie kwasu mrówkowego jako notatki
- **WHEN** użytkownik wybierze „Odparowywanie kwasu mrówkowego”, poda datę od, datę do i ilość środka w `ml`, a następnie zapisze formularz
- **THEN** w `hives/{hiveId}/notes` powstaje notatka z markerem `[BeeLog leczenie v1]`, polem `varroaTreatment == true`, nazwą zabiegu, zakresem dat, ilością w `ml` oraz tagiem `leczenie`

### Requirement: Odnotowanie wyjęcia pasków na notatce zabiegu
Każda notatka zabiegu „Zastosowanie pasków” bez oznaczonego wyjęcia SHALL wyświetlać w zakładce „Zwalczanie Warrozy” przycisk jednego kliknięcia **„Odnotuj wyjęcie pasków”**. Kliknięcie SHALL zapisać na tym samym dokumencie notatki `stripsRemoved == true` i `stripsRemovedDate == currentDate` oraz zaktualizować opis notatki o datę wyjęcia.

#### Scenario: Oznaczenie wyjęcia pasków jednym kliknięciem
- **GIVEN** ul ma zapisany zabieg „Zastosowanie pasków” bez oznaczonego wyjęcia
- **WHEN** użytkownik kliknie przycisk „Odnotuj wyjęcie pasków” w zakładce „Zwalczanie Warrozy”
- **THEN** dokument notatki zostaje zaktualizowany o `stripsRemoved == true` i dzisiejszą datę `stripsRemovedDate`
- **AND** przycisk znika, a karta zabiegu pokazuje status „Wyjęte” z datą

### Requirement: Alert To-Do i na karcie ula po terminie wyjęcia pasków
Gdy ul ma zabieg „Zastosowanie pasków” bez oznaczonego wyjęcia (`stripsRemoved /= true`) oraz `currentDate > dataDo`, system SHALL generować krytyczny alert `(!)` w widoku „Do zrobienia” i na karcie ula w pasiece towarowej. Po odnotowaniu wyjęcia alert SHALL natychmiast zniknąć.

#### Scenario: Przeterminowane paski generują alert To-Do i na karcie ula
- **GIVEN** ul ma zabieg „Zastosowanie pasków” z `dataDo` wcześniejszą niż `currentDate` i `stripsRemoved` ustawionym na `false`
- **WHEN** użytkownik wyświetli listę uli pasieki towarowej lub widok „Do zrobienia”
- **THEN** ul ma krytyczny alert `(!)` informujący o niewyjętych paskach po terminie

#### Scenario: Alert znika po odnotowaniu wyjęcia pasków
- **GIVEN** ul ma aktywny alert o przeterminowanych paskach
- **WHEN** użytkownik kliknie „Odnotuj wyjęcie pasków”
- **THEN** alert znika zarówno z karty ula w pasiece towarowej, jak i z widoku „Do zrobienia”
