# Spec Delta

## MODIFIED Requirements

### Requirement: Kalendarz terminów serii hodowlanych
Widok Hodowli matek SHALL udostępniać podwidok kalendarza prezentujący terminy etapów serii zaplanowanych i aktywnych, wyliczone z ich zapisanych harmonogramów. Widok tygodnia kalendarza SHALL wyświetlać kolejne dni w układzie pionowym (jeden pod drugim) zamiast poziomego, a kolejne zadania/wydarzenia dla danego dnia SHALL być wyświetlane jako lista jedno wydarzenie pod drugim. Wydarzenie SHALL wskazywać numer serii i etap oraz prowadzić do szczegółów tej serii.

#### Scenario: Przegląd terminów tygodnia w układzie pionowym
- **GIVEN** serie mają terminy przekładania, transferu, izolacji lub wygryzienia w wybranym tygodniu
- **WHEN** użytkownik otwiera tydzień w kalendarzu
- **THEN** kolejne dni są wyświetlane pionowo (jeden pod drugim), a przypadające w danym dniu terminy są listą jedno wydarzenie pod drugim, wskazując numer serii i nazwę etapu

#### Scenario: Przejście do serii
- **WHEN** użytkownik wybiera wydarzenie kalendarza
- **THEN** aplikacja otwiera szczegóły przypisanej serii

#### Scenario: Bieżące i zaległe terminy
- **GIVEN** wydarzenia przypadają dziś lub ich termin minął
- **WHEN** kalendarz jest wyświetlany
- **THEN** wydarzenia bieżące i zaległe są wizualnie odróżnione od przyszłych

#### Scenario: Nawigacja po tygodniach
- **WHEN** użytkownik przechodzi do poprzedniego lub następnego tygodnia
- **THEN** kalendarz pokazuje terminy wybranego zakresu, a powrót do bieżącego tygodnia jest dostępny

#### Scenario: Brak terminów
- **GIVEN** w wybranym zakresie nie ma terminów serii
- **WHEN** użytkownik ogląda kalendarz
- **THEN** widzi czytelny komunikat o braku zaplanowanych prac
