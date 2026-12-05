# Tasks

## 1. Widok szczegółów ulika weselnego

- [ ] 1.1 Przenieść `ulikTimelineView` z treści `collapsibleSection` bezpośrednio nad przełącznik „Ustawienia” i dodać stabilny `data-testid`; zweryfikuj w `make e2e_test`, że oś czasu jest widoczna przy zwiniętych i rozwiniętych ustawieniach oraz nie występuje w zwijanej treści.
- [ ] 1.2 Dodać pomocniczy widok podsumowania tylko do odczytu z terminem wygryzienia, terminem unasiennienia oraz kolorem i numerem opalitka; umieścić go pod przełącznikiem „Ustawienia” i dodać etykiety i18n oraz `data-testid`. Zweryfikuj w `make e2e_test` widoczność przy zwiniętych ustawieniach, aktualizację po zmianie pól oraz placeholdery dla braku daty i opalitka.
- [ ] 1.3 Usunąć nagłówki „Dane Uliku Weselnego” i „Stan i Matka Pszczela”, zachowując bieżący stan i przyciski zmiany stanu; zweryfikuj w `make e2e_test`, że nagłówki nie występują, a stan i akcje pozostają widoczne i aktywne.
- [ ] 1.4 Ustawić odstęp między bieżącym stanem a pierwszym przyciskiem zmiany stanu na taki sam jak między kolejnymi przyciskami; zweryfikuj w `make e2e_test` lub przez pomiar stylów, że wartości są równe.

## 2. Testy i dokumentacja

- [ ] 2.1 Dodać lub rozszerzyć testy jednostkowe Elm dla formatowania podsumowania i statusów, jeśli logika zostanie wydzielona do czystej funkcji; zweryfikuj `make elm_test`.
- [ ] 2.2 Zaktualizować scenariusze E2E `e2e/mating-apiaries.spec.js` o nowe `data-testid`, widoczność osi czasu i podsumowania przy zwiniętych ustawieniach oraz brak usuniętych nagłówków; zweryfikuj `make e2e_test`.
- [ ] 2.3 Sprawdzić `README.md` pod kątem opisu widoku ulika weselnego i zaktualizować go tylko, jeśli zmiana wpływa na opisane funkcje; dopisać wpis do `CHANGELOG.md` i zweryfikować `make test_openspec`.

## Workflow follow-up

- Zarchiwizować zmianę po zakończeniu implementacji i spełnieniu wymagań przeglądu projektu.
- Zweryfikować zarchiwizowaną specyfikację i wynik `make test_openspec`.
