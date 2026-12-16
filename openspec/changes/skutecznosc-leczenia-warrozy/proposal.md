# Proposal: Skuteczność leczenia warrozy

> **Status: ZABLOKOWANA** — implementacja tej zmiany jest zablokowana przez brak zaimplementowanego odnotowywania zabiegów leczenia warrozy (zostanie zdefiniowane w osobnej specyfikacji przez użytkownika).

## Why
Dotychczasowe podejście wymagało od pszczelarza ręcznego rejestrowania osobnej pary pomiarów (przed i po zabiegu) w dedykowanym formularzu „Skuteczność leczenia”, co duplikowało zwykłe pomiary warrozy i nie powiązywało ich z rzeczywistymi zabiegami leczniczymi (jednodniowymi, np. sublimacją, lub rozłożonymi w czasie, np. paskami). Zamiast osobnego formularza na dwa pomiary skuteczność powinna być wyliczana automatycznie na podstawie istniejących pomiarów warrozy najbliższych przed i po danym zabiegu (wykonanych tą samą metodą), a same zabiegi powinny być widoczne na wykresie monitorowania warrozy.

## What Changes
- **Usunięcie formularza na 2 pomiary (przed i po leczeniu):** z zakładki „Monitorowanie warrozy” w karcie ula towarowego usunięty zostaje formularz rejestracji pomiaru przed i po zabiegu (`Pomiar przed zabiegiem` / `Pomiar po zabiegiem`) oraz powiązana obsługa zapisu z `[LECZENIE] przed|po`.
- **Wyliczanie skuteczności z istniejących pomiarów i zabiegów:** dla każdego odnotowanego zabiegu leczenia warrozy aplikacja automatycznie wyszukuje najbliższy istniejący pomiar warrozy **przed** zabiegiem oraz najbliższy istniejący pomiar **po** zabiegu, przy czym oba pomiary muszą być wykonane **tą samą metodą** (`osyp` albo `na100pszczol`).
- **Obsługa zabiegów jednodniowych i okresowych:** algorytm doboru pomiarów oraz wizualizacja obsługują zarówno zabiegi jednodniowe (np. sublimacja w konkretnym dniu), jak i zabiegi trwające przez pewien okres (np. paski od daty rozpoczęcia do daty zakończenia).
- **Zaznaczenie zabiegów na wykresie monitorowania warrozy:** w podwidoku „Monitorowanie warrozy” pasieki towarowej zabiegi są zaznaczone na osi czasu wykresu (punkt/linia dla zabiegu jednodniowego, przedział dla zabiegu wielodniowego).

## Decisions
1. **Zastąpienie podejścia v1 (2 dedykowane pomiary):** ~~wymagane są dwa osobne pomiary w formularzu przed/po zabiegu (`[LECZENIE] przed|po`)~~ → *(zastąpione w 2026-12-15)* usuwamy formularz na 2 pomiary; skuteczność liczy się z istniejących pomiarów warrozy (`[BeeLog warroza v1]`) najbliższych przed i po zabiegu.
2. **Zgodność metody:** pomiar przed i pomiar po zabiegu użyte do wyliczenia skuteczności dla danego zabiegu MUST być wykonane tą samą metodą (`osyp` z `osyp` albo `na100pszczol` z `na100pszczol`).
3. **Czas trwania zabiegu:** zabieg może być zdarzeniem jednodniowym (pojedyncza data, np. sublimacja) albo trwać przez okres od daty początkowej do końcowej (np. paski).
4. **Widoczność na wykresie:** zabiegi są zaznaczane na wykresie monitorowania warrozy (`varroa-monitoring`).
5. **Blokada wdrożenia:** implementacja zależy od osobnej, jeszcze nieutworzonej specyfikacji odnotowywania zabiegów leczenia warrozy (która zdefiniuje model danych, formularz i zapis zabiegów).

## Capabilities

### New Capabilities
- `varroa-treatment-efficacy`: automatyczna ocena skuteczności leczenia warrozy na podstawie zabiegów i najbliższych istniejących pomiarów tej samej metody przed i po zabiegu oraz prezentacja zabiegów na wykresie.

### Modified Capabilities
- `varroa-monitoring`: zaznaczenie zabiegów jednodniowych i wielodniowych na wykresie monitorowania warrozy.
- `commercial-hive-detail-tabs` / zakładka „Monitorowanie warrozy” w karcie ula towarowego: usunięcie formularza 2 pomiarów (przed i po zabiegu).

## Impact
- Affected specs: `varroa-monitoring`, `skutecznosc-leczenia-warrozy` (oraz docelowo specyfikacja odnotowywania zabiegów leczenia warrozy).
- Affected code (po odblokowaniu): `frontend/src/Varroa/Treatment.elm`, `frontend/src/Views/VarroaPanel.elm`, `frontend/src/Update/Varroa.elm`, `frontend/src/Varroa/Chart.elm`, `frontend/src/I18n/HiveDetail.elm`, `frontend/src/I18n/CommercialHives.elm`, `frontend/tests/VarroaTest.elm`, `e2e/views/commercial/varroa.spec.js`.
- Zależność blokująca: osobny OpenSpec definiujący odnotowywanie zabiegów leczenia warrozy.
- Testy: `make elm_test`, `make e2e_test`, `make test_openspec`.
