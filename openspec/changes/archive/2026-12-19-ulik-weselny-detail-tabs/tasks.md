# Zadania: Zakładki widoku głównego i ustawień w karcie ulika weselnego

> Zmiana OpenSpec `ulik-weselny-detail-tabs` została zaimplementowana w kodzie aplikacji (typ `UlikDetailTab`, pole `ulikDetailTab` w modelu, komunikat `SetUlikDetailTab`, pasek zakładek w `Views.UlikDetail.elm`, renderowanie tylko aktywnej treści, etykiety PL/EN, testy Elm i E2E). Wszystkie pozycje implementacyjne i weryfikacyjne zostały zakończone i oznaczone jako ukończone.

- [x] 1. Domknąć przegląd Grill me, zapisać decyzje i zdjąć `#TO_REVIEW` ze `spec.md`; `make test_openspec` (strict) przechodzi.
- [x] 2. Dodać typ zakładki ulika (`UlikDetailTab = MainTab | SettingsTab`) oraz pole stanu sesyjnego w `Model` (`frontend/src/Types/Core.elm`).
- [x] 3. Dodać komunikat `SetUlikDetailTab` i obsługę w `Update` (zmiana zakładki bez zapisu, reset do `MainTab` przy otwarciu/ponownym otwarciu karty ułika).
- [x] 4. Dodać pasek zakładek „Widok główny" / „Ustawienia" w `Views.UlikDetail.elm` (wzorzec `ui-tabs`/`ui-tab` z `Ui.Components`, `aria-selected`, fokus, cel ≥ 44 px, zawijanie) i renderować tylko aktywną treść.
- [x] 5. Przenieść pola konfiguracyjne z zwijanej sekcji „Ustawienia" do zakładki „Ustawienia" (nazwa, typ, daty, matka/opalitek, NFC); usunąć zwijaną sekcję `Ui.collapsibleSection` dla ułika.
- [x] 6. Dodać etykiety PL/EN dla zakładek w `I18n.UlikDetail.elm`.
- [x] 7. Dodać testy Elm i E2E: dwie zakładki, domyślna „Widok główny", renderowanie tylko aktywnej treści, przełączanie bez zapisu, reset przy ponownym otwarciu karty, dostępność i tryb ciemny.
- [x] 8. Zweryfikować brak nowych pól modelu, kolekcji, indeksów oraz zmian w `firestore.rules`.
- [x] 9. Zsynchronizować deltę specu do głównych speców (`collapsible-hive-settings`, `ui-ux-mating-hive-detail`) po implementacji; zaktualizować `CHANGELOG.md`, `README.md` (jeśli wymagane) oraz `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik lokalny, nie commitowany).
- [x] 10. Uruchomić `make elm_test`, `make e2e_test`, `make test_openspec` (oraz `make all_test` po implementacji) i domknąć przegląd Grill me.
