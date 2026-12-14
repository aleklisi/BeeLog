# Proposal: Progi bezpieczeństwa porażenia warrozą

## Why
Wykres „Monitorowanie warrozy” pokazuje pomiary i trendy, ale nie daje punktu odniesienia: pszczelarz nie wie, od jakiego poziomu porażenia w danym miesiącu powinien reagować. Progi są zależne od miesiąca sezonu i od metody pomiaru (naturalny osyp ma inną skalę niż test pudrowy/flotacja), więc muszą być konfigurowalne osobno dla każdej metody i miesiąca.

## What Changes
- W Ustawieniach, w sekcji „Monitorowanie warrozy”, pojawia się blok „Bezpieczne progi porażenia na kolejne miesiące” z dwiema niezależnie zwijanymi tabelami — po jednej na metodę. Każda tabela ma trzy kolumny: „Miesiąc”, „Poziom bezpieczny” i „Poziom alarmowy”, oraz dziewięć wierszy (marzec–listopad).
- Progi obejmują miesiące od marca do listopada i mają dwa poziomy dla każdej z dwóch metod: **bezpieczny** i **alarmowy** (9 miesięcy × 2 metody × 2 poziomy = 36 wartości).
- Wartości są globalne dla użytkownika (wspólne dla wszystkich pasieczysk), zapisywane w `users/{uid}.varroaThresholds`, z domyślnymi wartościami startowymi opartymi na wytycznych przekazanych przez użytkownika.
- Na wykresie monitorowania warrozy rysowane są progi metody aktualnie używanej przez pasiekę: linia progu bezpieczeństwa (zielona), linia progu alarmowego (czerwona) oraz trzy zacieniowane strefy tła — jasnozielona poniżej progu bezpieczeństwa, żółta między progiem bezpiecznym i alarmowym oraz czerwona powyżej progu alarmowego. Progi są linią łamaną: odcinek miesiąca łączy wartość tego miesiąca z wartością następnego miesiąca; od listopada do końca roku obowiązuje wartość listopadowa, a od początku roku do marca wartość marcowa.
- Progi są edytowane jako szkic i zapisywane jednym przyciskiem „Zapisz progi”, z walidacją (liczby nieujemne, bezpieczny ≤ alarmowy). Dostępny jest przycisk „Przywróć domyślne”.
- Progi nie są pomiarami: nie wpływają na trendy, czas podwojenia, legendę uli, tabelę danych ani licznik pominiętych pomiarów.

## Decisions
1. **Zakres przechowywania:** globalnie per użytkownik w `users/{uid}.varroaThresholds`, wspólne dla wszystkich pasieczysk. Progi to sezonowa norma, nie dana pasieki; edycja w Ustawieniach nie wymaga wyboru pasieki. (Grill me, pytanie 1 → odpowiedź A)
2. **Dwa poziomy:** dla każdej metody i miesiąca zapisywane są dwa progi — bezpieczny i alarmowy. Bezpieczny wyznacza górną granicę strefy bezpiecznej, alarmowy dolną granicę strefy ryzyka. (Grill me, pytanie 4 → odpowiedź B)
3. **Rysowanie:** na wykresie widoczne są wyłącznie progi metody bieżącej pasieki (osyp albo test pudrowy), jako linie łamane i trzy zacieniowane strefy: jasnozielona poniżej progu bezpieczeństwa, żółta między progami, czerwona powyżej progu alarmowego. Wartości drugiej metody pozostają zapisane i pojawiają się po zmianie metody. Jedna oś Y ma jedną jednostkę, więc nie rysujemy obu metod jednocześnie. (Grill me, pytanie 3 → odpowiedź A; uzupełnienie użytkownika: kolory stref, zwijane tabele per metoda, interpolacja między miesiącami)
4. **Wartości domyślne:** wartości startowe pochodzą z wytycznych użytkownika (wczesna wiosna, pełnia sezonu, późne lato, jesień); marzec i listopad są ekstrapolacją odpowiednio wczesnej wiosny i późnej jesieni i wymagają potwierdzenia eksperckiego. Domyślne wartości są zapisane w `spec.md` i `design.md`.
5. **Zapis:** edycja odbywa się na lokalnym szkicu, a „Zapisz progi” waliduje całą tabelę i wykonuje jeden zapis do `users/{uid}`. Odrzucono zapis natychmiastowy każdego z 36 pól ze względu na koszt zapisów i stany pośrednie. (Grill me, pytanie 5 → odpowiedź A)
6. **Zgodność wsteczna:** brak pola `varroaThresholds` w starszych ustawieniach oznacza wartości domyślne; odczyt nie wymaga migracji ani zapisu do Firestore.
7. **Zakres sezonu i interpolacja:** progi są linią łamaną łączącą wartości kolejnych miesięcy (odcinek marca łączy wartość marcową z kwietniową itd.). Od 1 stycznia do 1 marca obowiązuje wartość marcowa, a od 1 listopada do 31 grudnia wartość listopadowa; na granicy lat linia przeskakuje do wartości marcowej nowego roku. Wykres rysuje progi przez cały rok, nie tylko w miesiącach sezonu.

## Capabilities

### New Capabilities
- Brak nowej capability; funkcja rozszerza istniejące capability `varroa-monitoring` i `settings-and-user`.

### Modified Capabilities
- `varroa-monitoring`: model progów per metoda i miesiąc, renderowanie linii progowych i stref ryzyka na wykresie, legenda i opis progów.
- `settings-and-user`: blok „Bezpieczne progi porażenia na kolejne miesiące” w sekcji „Monitorowanie warrozy”, edycja, walidacja i zapis progów.

## Impact
- Affected specs: `openspec/specs/varroa-monitoring/spec.md`, `openspec/specs/settings-and-user/spec.md`.
- Affected code: `Types/Core.elm`, `Types/User.elm`/`Types/Decoders.elm`, `Ports.elm`, `frontend/src/js/settings.mjs`, `Main.elm`, `ModelSync.elm`, `Update/Settings.elm`, `Update/Varroa.elm`, `Views/Settings.elm`, `Views/PasieczyskoTowarowe.elm`, `Varroa/Chart.elm`, nowy `Varroa/Thresholds.elm`, `I18n/Settings.elm`, `I18n/Common.elm`.
- Firestore: nowe pole `varroaThresholds` w istniejącym dokumencie `users/{uid}`; bez nowej kolekcji, indeksu i reguł (reguły użytkownika już obejmują własny dokument).
- Testy: `make elm_test`, `make e2e_test`, `make test_openspec`.

## Pytania i odpowiedzi
- Gdzie edytować progi? → W Ustawieniach, w sekcji „Monitorowanie warrozy”, globalnie dla użytkownika.
- Ile wartości? → Dwa poziomy (bezpieczny, alarmowy) × dwie metody × dziewięć miesięcy.
- Czy pokazywać obie metody na wykresie? → Nie; tylko metodę bieżącej pasieki, bo oś Y ma jedną jednostkę.
- Czy progi są edytowalne? → Tak, z wartościami domyślnymi i walidacją.
