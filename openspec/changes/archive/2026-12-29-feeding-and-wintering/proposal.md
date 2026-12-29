# Proposal: Moduł karmienia i zimowli (`feeding-and-wintering`)

## Why

BeeLog ma już standardowy tag notatki `Karmienie` (`hive-note-tagging`) oraz zaawansowane panele dla miodobrania (`commercial-apiary-harvest-statistics`), poławiania pyłku (`polawianie-pylku-ule-towarowe`) i warrozy (`varroa-monitoring`, `zwalczanie-warrozy-ule-towarowe`). Brakuje jednak ustrukturyzowanej ewidencji:

- **karmienia** (typ pokarmu, dawka w kg lub litrach, łączna ilość podanego pokarmu na rodzinę w sezonie/zakarmianiu jesiennym),
- **zimowli** (ocena przygotowania do zimy, wyniki zimowania, data oblotu wiosennego i straty zimowe).

Bez tego pszczelarz musi ręcznie czytać luźne notatki, żeby sprawdzić, czy rodzina dostała docelową dawkę pokarmu albo ile rodzin nie przeżyło zimy.

## What Changes

- **Zakładka „Karmienie i zimowla” w karcie ula towarowego** (warunkowa lub zawsze widoczna — do potwierdzenia w decyzji 1):
  - **Formularz karmienia:** data, typ pokarmu (`Syrop 3:2`, `Syrop 1:1`, `Inwert`, `Ciasto`, `Inny`), ilość i jednostka (`l` lub `kg`), opcjonalna notatka.
  - **Zapis jako notatka ula** ze znacznikiem `[BeeLog karmienie v1]` i kluczami `[DATA]`, `[TYP]`, `[ILOSC]`, `[JEDNOSTKA]`, `[SEZON]` oraz tagiem `karmienie` (analogicznie do `[BeeLog leczenie v1]`), więc wpis od razu pojawia się też w zwykłej liście notatek.
  - **Podsumowanie na karcie ula:** łączna dawka w wybranym sezonie (osobno `kg` i `l`, bez mieszania jednostek) oraz historia wpisów karmienia.
  - **Sekcja zimowli:** prosty zapis stanu zimowli dla sezonu (`przygotowanie`, `obserwowana`, `przezimowała`, `strata zimowa`), opcjonalna data oblotu wiosennego, szacowana siła rodziny (1–5) i przyczyna straty (opcjonalnie). Zapis jako notatka ze znacznikiem `[BeeLog zimowla v1]`.
- **Podsumowanie karmienia i zimowli na poziomie pasieki towarowej:**
  - Widok tylko do odczytu w pasiece towarowej: tabela / wykres słupkowy łącznych dawek karmienia per ul dla wybranego zakresu dat / sezonu (domyślnie jesień: 1.08–31.10 lub cały rok) oraz zliczenie rodzin przezimowanych vs straty zimowe (`% strat`).
  - Eksport podsumowania do CSV.
- **Tłumaczenia PL/EN, tryb jasny/ciemny, `Ui.Components`.**

Poza zakresem:
- Automatyczne przeliczanie cukru na suchą masę syropu (w v1 trzymamy surowe `kg` i `l`; można dodać w przyszłości jako opcjonalny przelicznik).
- Nowe kolekcje lub zmiany w `firestore.rules` (korzystamy wyłącznie z istniejącej kolekcji notatek ula).
- Migracja starych luźnych notatek z tagiem `Karmienie` (pozostają widoczne w notatkach; nie są zgadywane/parsowane).

## Decisions

1. **Widoczność zakładki w karcie ula:**
   - A. Zawsze widoczna w ulu towarowym (jak `Zwalczanie Warrozy`).
   - B. Włączana przełącznikiem w ustawieniach pasiek towarowych (jak `Poławianie pyłku`).
   - *Decyzja właściciela: B* — moduł jest opcjonalny i domyślnie wyłączony; po włączeniu pokazuje zakładkę ula oraz podwidok pasieki.
2. **Format zapisu w Firestore:** strukturyzowane notatki tekstowe ze znacznikami `[BeeLog karmienie v1]` / `[BeeLog zimowla v1]` i tagiem `karmienie`, bez nowych kolekcji i bez zmian w `firestore.rules`. *Przyjęte w zakresie tej zmiany; spójne z `akcje-ule-towarowe` i `zwalczanie-warrozy-ule-towarowe`.*
3. **Jednostki:** osobna suma dla `l` i `kg` (brak niejawnego mieszania lub przybliżonej konwersji w v1). *Przyjęte w zakresie tej zmiany.*
4. **Powiązanie z `isActive`:** przy zaznaczeniu `strata zimowa` aplikacja proponuje (nie wymusza automatycznie) przełączenie `isActive = false` dla ula w ustawieniach pasieczyska. *Status: propozycja (do potwierdzenia przez właściciela).*
5. **Brak automatycznych alertów To-Do w v1:** ewentualne progi minimalnej dawki i przypomnienie o zakarmianiu zostawiamy jako osobny krok po zebraniu feedbacku. *Status: propozycja.*

## Capabilities

### New Capabilities

- `feeding-and-wintering`: rejestracja karmień uli towarowych, podsumowania sezonowe i wykres w pasiece, rejestracja statusu zimowli i strat zimowych oraz eksport CSV.

### Modified Capabilities

- Brak. Wykorzystuje istniejący tag `karmienie` (`hive-note-tagging`) i spójne wzorce `commercial-hive-detail-tabs`, `commercial-apiary-harvest-statistics`, `aktywnosc-ula`.

## Impact

- Pliki: nowy moduł parsera/agregacji (np. `frontend/src/Feeding/Record.elm` — analogicznie do `Harvest/Aggregation.elm`), zakładka w `Views/HiveDetail.elm`, podwidok w `Views/PasieczyskoTowarowe.elm`, `I18n/CommercialHives.elm`, testy Elm i E2E.
- Brak nowych kolekcji, indeksów, portów sieciowych czy zmian w `firestore.rules`.
