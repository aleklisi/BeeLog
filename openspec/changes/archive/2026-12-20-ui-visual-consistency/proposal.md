# Proposal: Ujednolicenie wyglądu elementów UI na różnych widokach

## Why

BeeLog ma już wspólny moduł `frontend/src/Ui/Components.elm` oraz klasy `.ui-*` w `frontend/src/styles.css`, a spec `ui-component-standards` opisuje ogólne zasady. Mimo to wiele widoków nadal używa własnych, równoległych klas i stylów inline:

- przyciski: `settings-primary-action`, `settings-secondary-action`, `settings-preference-action`, `settings-icon-destructive-action`, `save-action`, `secondary-action`, `destructive-action`, `qr-custom-btn`, `mating-state-*` oraz zwykłe `<button>` z fallbackiem w `styles.css`,
- pola formularzy i karty: część widoków korzysta z `inputClass`/`card`, część z surowych klas Tailwind lub stylów inline,
- widoki `PublicDirectory`, `PublicProfile`, `PublicHeader`, `PrivacyPolicy`, `NotFound`, `Access`, `ConsentBanner`, `QueenRearing/*` nie importują `Ui.Components` w całości lub wcale.

Efektem są różnice w wysokości i promieniu przycisków, odstępach sekcji, wyrównaniu etykiet, nagłówkach stron, zakładkach, stanach `hover`/`focus`/`disabled` oraz w wyglądzie kart między widokami. Celem tej zmiany jest systematyczne ujednolicenie wyglądu wszystkich powtarzających się elementów UI we wszystkich widokach aplikacji bez zmiany palety kolorów, zachowania ani kontraktów testowych.

## What Changes

- Rozszerzenie wspólnego modułu `Ui.Components` i klas `.ui-*` w `styles.css` o brakujące elementy i warianty: rozmiary komponentów, nagłówki sekcji, zakładki, paski akcji, modale, tabele/listy, komunikaty pustych stanów, badge oraz spójne tokeny odstępów, typografii, promieni i cieni.
- Migracja wszystkich widoków (w tym publicznych i powierzchni wspólnych) do wspólnych komponentów/klas: przyciski według ról, pola formularzy, karty/podkarty, nagłówki stron, sekcje zwijane, grupy akcji, modale, zakładki i puste stany.
- Zachowanie istniejącej palety i ról kolorów (`ui-theme-colors`, `app-branding`, kolory stanów ulików, kolory przycisków pasiek/uli) oraz wyjątków domenowych (NFC, Voice, MatingState, Korpus, tagi notatek) — z ujednoliceniem wymiarów, odstępów i stanów interakcji.
- Zachowanie wszystkich `data-testid`, etykiet i18n, walidacji, zdarzeń i przepływów użytkownika.
- Dodanie testu strażniczego (Elm/statyczny) wykrywającego regresje: widoki korzystające z surowych/legacy klas zamiast wspólnych komponentów oraz brak importu `Ui.Components` w widokach.
- Aktualizacja `ui-component-standards` (lub nowa specyfikacja `ui-visual-consistency` jako delta) — patrz `specs/ui-visual-consistency/spec.md`.
- Brak zmian w modelu danych, Cloud Firestore, regułach bezpieczeństwa, indeksach, portach JS i routingu.

## Capabilities

### New Capabilities
- `ui-visual-consistency`: spójny wygląd, wymiary, odstępy, typografia i stany interakcji wszystkich powtarzających się elementów UI we wszystkich widokach BeeLog, realizowany przez wspólne komponenty `Ui.Components` i klasy `.ui-*`.

### Modified Capabilities
- Brak zmian wymagań w istniejących specach; nowa specyfikacja uszczegóławia i egzekwuje zasady z `ui-component-standards`, `ui-theme-colors` i `ui-responsive-layout`, nie zmieniając ich ustaleń.

## Impact

- `frontend/src/Ui/Components.elm`: rozszerzenie katalogu komponentów (warianty, rozmiary, nagłówki sekcji, zakładki, puste stany, badge, tabele/listy).
- `frontend/src/styles.css`: tokeny i klasy `.ui-*`, stopniowe wycofywanie legacy klas przycisków/sekcji i redukcja selektorów `:not(...)`.
- `frontend/src/Views/*.elm` oraz `frontend/src/Views/QueenRearing/*.elm`: migracja do wspólnych komponentów/klas we wszystkich widokach, w tym publicznych (`Landing`, `Login`, `PublicDirectory`, `PublicProfile`, `PublicHeader`, `PrivacyPolicy`, `NotFound`, `Access`, `ConsentBanner`).
- `frontend/tests/` i/lub `e2e/`: test strażniczy spójności komponentów oraz testy E2E/DOM potwierdzające wspólne klasy ról na kluczowych widokach.
- `README.md`: bez zmian (zmiana wewnętrzna UI, nie zmienia funkcji ani konfiguracji); potwierdzić w podsumowaniu zadania.
- Brak zmian w `src/firebase.js`, `firestore.rules`, `firestore.indexes.json`, `functions/` i `openspec/specs/` poza ewentualną synchronizacją po archiwizacji.

## Decisions

1. **Zakres widoków (1A):** wszystkie widoki aplikacji łącznie z publicznymi (landing, logowanie, katalog publiczny, profil publiczny, polityka prywatności) oraz powierzchniami wspólnymi (Header, Notifications, Modals, ConsentBanner, Access, NotFound).
2. **Podejście techniczne (2A):** rozszerzyć istniejący `Ui.Components` i klasy `.ui-*`/`styles.css` o tokeny i warianty, a następnie zmigrować widoki do wspólnych komponentów; bez nowej biblioteki ani nowego design-systemu.
3. **Zakres elementów (3A):** wszystkie powtarzające się elementy — przyciski, pola formularzy (input/select/textarea/label), karty i sekcje, nagłówki stron, zakładki, paski akcji, modale, tabele/listy, komunikaty pustych stanów i badge; realizacja etapami według priorytetów w `tasks.md`.
4. **Granice zmian wizualnych (4A):** zachować obecną paletę i role kolorów (`ui-theme-colors`, kolory stanów ulików, branding, kolory przycisków pasiek/uli) oraz wszystkie `data-testid` i zachowanie; ujednolicić wymiary, odstępy, typografię, promienie, cienie, strukturę komponentów i stany `hover`/`focus`/`disabled`/`active`.
5. **Konsolidacja widoków (5A):** zachować istniejący podział ekranów i nawigację; ujednolicać wspólne komponenty, układy i wzorce interakcji. Reorder kart pasieczysk i uli używa przeciągania całej karty bez osobnego widocznego uchwytu; obsługa klawiaturą pozostaje dostępna.

## Status wdrożenia (2026-12-20)

Zmiana jest już wdrożona w codebase. `Ui.Components` zawiera role i rozmiary przycisków, nagłówki sekcji, zakładki, puste stany, badge, tabele/listy i modale; wspólne klasy oraz style obu motywów są w `frontend/src/styles.css`. Widoki aplikacji importują moduł, a test strażniczy znajduje się w `e2e/cross-cutting/component-standards.spec.js`. Karta ula towarowego obsługuje przeciąganie i reorder strzałkami bez osobnego uchwytu.

Testy Elm i pełne E2E są uruchamiane przez `make elm_test` i `make e2e_test`; wyniki bieżącej walidacji zapisano w `notes_and_questions.md`. Zmiana pozostaje wyłącznie prezentacyjna: bez modyfikacji danych, uprawnień, portów ani routingu.
