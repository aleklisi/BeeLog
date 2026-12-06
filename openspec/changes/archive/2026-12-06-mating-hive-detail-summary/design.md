# Design

## Context

`UlikDetailView` (`frontend/src/Views/UlikDetail.elm`) renderuje dziś całą konfigurację, w tym oś czasu, we wspólnej zwijanej sekcji `Ui.collapsibleSection`. Bieżący stan i akcje zmiany stanu znajdują się poza sekcją, ale nad nimi są nagłówki „Dane Uliku Weselnego” i „Stan i Matka Pszczela”. Oś czasu ma już wydzieloną funkcję `ulikTimelineView`, a daty i opalitek korzystają z istniejących pól `UlikWeselny`. Zobacz `proposal.md` — Why.

## Goals / Non-Goals

**Goals:** Przenieść oś czasu nad przełącznik ustawień, dodać czytelne podsumowanie tylko do odczytu pod przełącznikiem i uporządkować nagłówki oraz odstępy w widoku ulika.

**Non-Goals:** Zmiany w `HiveDetailView`, modelu danych, Firestore, uprawnieniach, zapisie formularzy, persystencji stanu zwijania i tłumaczeniach innych widoków.

## Decisions

- **Oś czasu poza sekcją:** wywołanie `ulikTimelineView` przenosimy z listy treści `collapsibleSection` bezpośrednio nad nią. Funkcja pozostaje bez zmian, więc kolory, legenda i obliczenia są współdzielone z listą ulików.
- **Podsumowanie tylko do odczytu:** dodajemy mały helper `ulikOperationalSummary`, który renderuje daty i opalitek z istniejącego modelu. Umieszczamy go między `collapsibleSection` a blokiem bieżącego stanu. Edytowalne pola pozostają w ustawieniach, dzięki czemu nie zmienia się obsługa `UpdateUlikField`.
- **Puste wartości:** brak daty pokazujemy jako „-”, a brak opalitka jako „Brak opalitka”; etykiety przechodzą przez `t.localize`, aby zachować i18n. Nowe teksty dodajemy do `I18n.elm`.
- **Nagłówki:** usuwamy wyłącznie elementy `h3` z tekstami „Dane Uliku Weselnego” i „Stan i Matka Pszczela”. Struktura pól, bieżący stan i przyciski pozostają bez zmian.
- **Odstęp akcji:** kontener stanu i przycisków dostaje wspólny układ `flex-direction: column` z `gap: 8px` (tyle, ile dziś między przyciskami) albo równoważny `margin-top` pierwszego przycisku. Nie zmieniamy kolejności ani logiki akcji.
- **Testy:** dodajemy `data-testid` dla podsumowania i osi czasu, aby E2E mogło sprawdzić widoczność przy zwiniętych ustawieniach. Jeśli wydzielimy czystą funkcję formatującą podsumowanie, pokrywamy ją testem jednostkowym.

## Risks / Trade-offs

- **Duplikacja informacji** (daty w podsumowaniu i w ustawieniach) → podsumowanie jest tylko do odczytu i wyraźnie oddzielone od formularza; edycja pozostaje w jednym miejscu.
- **Dodatkowa treść nad ustawieniami na małym ekranie** → podsumowanie ma zwarty układ i zawija się w pionie; sprawdzamy brak poziomego przewijania w E2E.
- **Selektory testów zależne od tekstu** → dodajemy stabilne `data-testid` dla osi czasu i podsumowania.
- **Rozbieżność z `HiveDetailView`** → zmiana jest świadomie ograniczona do ulika weselnego; wspólne komponenty pozostają nietknięte.
