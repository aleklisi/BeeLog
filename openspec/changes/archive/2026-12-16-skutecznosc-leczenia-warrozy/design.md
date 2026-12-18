# Design: Skuteczność leczenia warrozy

> **Status: ZAIMPLEMENTOWANA** — odblokowana przez `zwalczanie-warrozy-ule-towarowe` (zarchiwizowane 2026-12-16).

## Overview
Zamiast ręcznego formularza dwóch pomiarów (przed i po zabiegu) w zakładce „Monitorowanie warrozy” karty ula aplikacja wykorzystuje istniejące pomiary warrozy (`[BeeLog warroza v1]`) oraz zarejestrowane zabiegi leczenia (`[BeeLog leczenie v1]`), aby automatycznie wyliczać skuteczność każdego zabiegu i nanosić zabiegi na wykres monitorowania warrozy.

## Usunięcie starego formularza
- Usunięto podformularze „Pomiar przed zabiegiem” i „Pomiar po zabiegu” z `Views/VarroaPanel.elm` oraz powiązane komunikaty i pola stanu w `Types/Core.elm` / `Update/Varroa.elm` (`varroaTreatmentBefore/After*`, `UpdateVarroaTreatmentField`, `SaveVarroaTreatmentMeasurement`, `VarroaMeasurementSaved`).
- Starsze notatki zawierające linię `[LECZENIE] przed|po` pozostają poprawnymi notatkami `[BeeLog warroza v1]` i nadal uczestniczą w wykresie oraz w doborze najbliższych pomiarów (bez migracji Firestore).

## Kontrakt danych zabiegu
Zabiegi pochodzą z notatek ula (`hives/{hiveId}/notes`) parsowanych przez `Varroa.TreatmentForm.parseNote`:
- identyfikator ula (`hiveId`) wynika z przynależności notatki do ula,
- typ zabiegu: `apiwarol`, `oxalic_acid`, `formic_acid`, `strips`,
- typ czasowy:
  - **jednodniowy**: `dateTo == Nothing` (notatka `[DATA]`), traktowany jak przedział `[date, date]`,
  - **okresowy**: `dateFrom` i `dateTo` (notatki `[DATA-OD]`/`[DATA-DO]`), `dateFrom <= dateTo`.
- Notatki zabiegów pasieki są dostępne w `model.notesByHive` dzięki `jsLoadVarroaTreatments` (ładowanemu przy wejściu na listę uli i w To-Do) oraz odświeżaniu notatek po zapisie zabiegu.

## Dobór najbliższych pomiarów i wyliczanie skuteczności
Dla danego zabiegu w przedziale `[T_start, T_end]` (dla zabiegu jednodniowego `T_start = T_end = date`) oraz zbioru pomiarów warrozy tego ula (`Varroa.Treatment.efficacyForTreatment`):
1. Dla każdej metody (`osyp`, `na100pszczol`) osobno:
   - wyszukaj najbliższy pomiar **ściśle przed** datą rozpoczęcia (`date < T_start`),
   - wyszukaj najbliższy pomiar **ściśle po** dacie zakończenia (`date > T_end`),
   - pomiary w dniu rozpoczęcia/zakończenia oraz w trakcie zabiegu wielodniowego są pomijane.
2. Para jest ważna wyłącznie wtedy, gdy oba pomiary mają **tę samą metodę**. Jeśli istnieją pary dla obu metod, wybierana jest para o najmniejszej łącznej odległości czasowej od zabiegu (remis: `osyp`).
3. Jeśli wynik pomiaru przed zabiegiem `before.result > 0`, skuteczność wynosi:
   `round(((before.result - after.result) / before.result) * 100)` %.
4. Jeśli `before.result == 0`, aplikacja nie dzieli przez zero i informuje o niemożności wyliczenia redukcji procentowej.
5. Gdy brak ważnej pary, panel informuje o brakującym pomiarze przed/po albo o braku pary pomiarów tej samej metody.

## Zaznaczenie zabiegów na wykresie (`Varroa/Chart.elm`)
- `Views/PasieczyskoTowarowe.elm` przekazuje do wykresu zabiegi wybranych uli pasieki sparsowane z `model.notesByHive` (z etykietą typu w PL/EN).
- Zabiegi przecinające widoczny zakres osi X (`Od`–`Do`) są rysowane w obszarze wykresu:
  - zabieg jednodniowy: pionowy znacznik — linia przerywana w dacie zabiegu + punkt u góry (`data-testid="varroa-treatment-marker"`),
  - zabieg wielodniowy: wyróżniony półprzezroczysty przedział od daty rozpoczęcia do zakończenia (`data-testid="varroa-treatment-range"`), przycięty do widocznego zakresu osi.
- Zabiegi poza zakresem dat nie są rysowane. W widoku „Wszystkie” widać zabiegi wszystkich uli (z nazwą ula, typem i datami w `<title>`), a wybór ula w legendzie filtruje też zabiegi do tego ula. Legenda zawiera pozycje dla zabiegu jednodniowego i okresowego; kolory mają warianty jasny/ciemny, teksty są tłumaczone PL/EN.
