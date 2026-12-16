# Design: Skuteczność leczenia warrozy

> **Status: ZABLOKOWANA** — wymaga zdefiniowania i zaimplementowania osobnej specyfikacji odnotowywania zabiegów leczenia warrozy.

## Overview
Zamiast ręcznego formularza dwóch pomiarów (przed i po zabiegu) w zakładce „Monitorowanie warrozy” karty ula, aplikacja wykorzystuje istniejące pomiary warrozy (`[BeeLog warroza v1]`) oraz zarejestrowane zabiegi leczenia (zdefiniowane w osobnej specyfikacji), aby automatycznie wyliczać skuteczność każdego zabiegu i nanosić zabiegi na wykres monitorowania warrozy.

## Usunięcie starego formularza
- Usunięcie podformularzy „Pomiar przed zabiegiem” i „Pomiar po zabiegu” z `Views/VarroaPanel.elm` oraz powiązanych komunikatów i pól stanu w `Types/Core.elm` / `Update/Varroa.elm` (`varroaTreatmentBeforeForm`, `varroaTreatmentAfterForm`, zapis `[LECZENIE] przed|po`).
- Starsze notatki zawierające linię `[LECZENIE] przed|po` pozostają poprawnymi notatkami `[BeeLog warroza v1]` i nadal uczestniczą w wykresie oraz w doborze najbliższych pomiarów (bez migracji Firestore).

## Model pojęciowy zabiegu (kontrakt z przyszłej specyfikacji)
Każdy zabieg leczenia powiązany z ulem dostarcza co najmniej:
- identyfikator ula (`hiveId`),
- nazwę / opis zabiegu (np. „Sublimacja kwasu szczawiowego”, „Paski”),
- typ czasowy:
  - **jednodniowy**: pojedyncza data `date` (traktowana jak przedział `[date, date]`),
  - **okresowy**: data rozpoczęcia `startDate` i data zakończenia `endDate` (`startDate <= endDate`).

## Dobór najbliższych pomiarów i wyliczanie skuteczności
Dla danego zabiegu w przedziale `[T_start, T_end]` (dla zabiegu jednodniowego `T_start = T_end = date`) oraz zbioru pomiarów warrozy tego ula:
1. Dla każdej metody (`osyp`, `na100pszczol`) osobno:
   - wyszukaj najbliższy pomiar **przed** zabiegiem (o dacie wcześniejszej niż `T_start`; szczegóły granicy `<=` vs `<` do doprecyzowania w przeglądzie po zdefiniowaniu speca zabiegów),
   - wyszukaj najbliższy pomiar **po** zabiegu (o dacie późniejszej niż `T_end`),
   - para jest ważna wyłącznie wtedy, gdy oba pomiary (`before` i `after`) istnieją i mają **tę samą metodę**.
2. Jeśli wynik pomiaru przed zabiegiem `before.result > 0`, skuteczność wynosi:
   `round(((before.result - after.result) / before.result) * 100)` %.
3. Jeśli `before.result == 0`, aplikacja nie dzieli przez zero i informuje o niemożności wyliczenia redukcji procentowej.

## Zaznaczenie zabiegów na wykresie (`Varroa/Chart.elm`)
- Zabiegi mieszczące się lub przecinające z widocznym zakresem osi X (`Od`–`Do`) są zaznaczane na wykresie monitorowania warrozy:
  - zabieg jednodniowy: pionowy znacznik / linia w dacie zabiegu,
  - zabieg wielodniowy: wyróżniony przedział czasowy od `startDate` do `endDate`.
- Szczegóły wizualne (kolory dla uli przy widoku „Wszystkie” vs pojedynczego ula, wpisy w legendzie, dymek/szczegóły zabiegu) zostaną doprecyzowane po utworzeniu specyfikacji odnotowywania zabiegów.
