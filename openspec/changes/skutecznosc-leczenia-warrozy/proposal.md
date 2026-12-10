# Proposal: Skuteczność leczenia warrozy

## Why
Pszczelarze stosujący zabiegi przeciwko warrozie nie mają w BeeLog możliwości oceny skuteczności leczenia. Ocena wymaga porównania liczby roztoczy w ulu przed zabiegiem oraz po jego przeprowadzeniu. Potrzebna jest funkcja pozwalająca zarejestrować dwa pomiary (przed i po zabiegu) oraz wyliczyć skuteczność leczenia na ich podstawie.

## What Changes
- W zakładce „Monitorowanie warrozy” w karcie ula towarowego pojawi się sekcja „Skuteczność leczenia”.
- Dla każdego ula użytkownik rejestruje pomiar liczby roztoczy przed zabiegiem (pomiar 1), przeprowadza zabieg, a następnie rejestruje pomiar po zabiegu (pomiar 2).
- Na podstawie obu pomiarów aplikacja ocenia skuteczność leczenia (np. redukcja liczby roztoczy w procentach).

## Decisions
1. **Dwa pomiary:** wymagane są dwa pomiary warrozy w ulu — przed zabiegiem i po zabiegu — każdy zapisywany jako notatka (`Note`) dla danego ula.
2. **Zabieg pomiędzy:** pomiar 2 jest rejestrowany dopiero po przeprowadzeniu zabiegu na warrozę.
3. **Ocena skuteczności:** na podstawie różnicy pomiędzy pomiarem 1 a 2 aplikacja wylicza skuteczność leczenia (redukcja roztoczy w procentach).
4. **Zapis:** wyniki zapisywane jako istniejące notatki ula, bez nowej kolekcji w Firestore.

## Capabilities

### New Capabilities
- `varroa-treatment-efficacy`: ocena skuteczności leczenia warrozy na podstawie dwóch pomiarów (przed i po zabiegu).

### Modified Capabilities
- Zakładka „Monitorowanie warrozy” w karcie ula towarowego (dodana sekcja „Skuteczność leczenia”).

## Impact
- Affected specs: `monitorowanie-warrozy`
- Affected code: `Types/Core.elm`, `Types/Decoders.elm`, `I18n.elm`, `frontend/src/index.js`, `Main.elm`, `Views/HiveDetail.elm`.
- Brak nowych kolekcji ani uprawnień w Firestore; dane zapisywane jako istniejące notatki ula.
- Testy: `make elm_test`, `make e2e_test`, `make test_openspec`.

## Pytania i odpowiedzi
- Czy ocena skuteczności ma być liczona automatycznie? → Tak, na podstawie dwóch pomiarów.
- Czy zabieg musi być zarejestrowany? → Pomiar 2 jest możliwy dopiero po zabiegu; rejestracja samego zabiegu opcjonalna na start.
