# Notatki i pytania — Zakładki w widoku Zasobów hodowli matek

## Fakty ustalone z kodu (AI-resolvable)

1. **Cztery zwijane sekcje w widoku zasobów:** `frontend/src/Views/QueenRearingResources.elm` — funkcja `sectionCard` (linie 30–120) renderuje nagłówek z chevronem, licznikiem i `ToggleSettingsSection`; karty `SectionBreederQueens`, `SectionStarters`, `SectionFinishers`, `SectionBreedingFrames` są wywoływane w liniach 466–519.
2. **Stan rozwinięcia jest współdzielony z Ustawieniami:** `model.expandedSettingsSections` (`frontend/src/Types/Core.elm:311`), przełączanie `ToggleSettingsSection` w `frontend/src/Update/Settings.elm:307–323`; `Views/Settings.elm:82–93` używa tych samych pól i nagłówków. `SectionBreederQueens`/`SectionStarters`/`SectionFinishers`/`SectionBreedingFrames` nie są dziś używane w Ustawieniach, ale `ToggleSettingsSection` i `SettingsSection` są tam potrzebne.
3. **Wzorzec zakładek w Hodowli matek:** `frontend/src/Views/QueenRearing.elm:89–175` — kontener `data-testid="qr-view-switcher"` z klasą `flex flex-wrap gap-2 mb-4`, przyciski `qr-custom-btn` z aktywnym stylem `bg-emerald-700 text-white shadow-sm` i wariantami `dark:`; przełączanie przez `SetQueenRearingSubView` (`Update/QueenRearingFilters.elm:157–178`) aktualizuje `model.queenRearingSubView` (`Types/Core.elm:290`, inicjalizacja `QRSubViewList` w `Main.elm:265`).
4. **Komunikaty zasobów:** `SaveQueenResource`, `EditQueenResource`, `DeleteQueenResource`, `QueenRearingInput`, `CancelQueenResourceEdit` są obsługiwane w `frontend/src/Update/QueenRearing.elm`; formularz i szczegóły zasobu (`QueenResourceDetailView`) działają niezależnie od sekcji.
5. **Nawigacja do szczegółów i powrót:** wiersze zasobów otwierają `NavigateTo (QueenResourceDetailView { kind, id })` (`Views/QueenRearingResources.elm:152`), a przycisk „← Zasoby” wraca przez `NavigateBack QueenRearingResourcesView` (linia 340).
6. **Testy E2E zasobów:** `e2e/views/queen-rearing/resources.spec.js` i `export.spec.js` klikają `qr-resource-toggle-<kind>` i szukają formularzy/list w `qr-resource-section-<kind>`; testy będą wymagały aktualizacji testid-ów zakładek.
7. **Specyfikacja główna jest nieaktualna względem kodu:** `openspec/specs/queen-rearing-resources/spec.md` opisuje trzy zwijane sekcje (Matki reproduktorki, Startery, Finishery), podczas gdy widok ma cztery (dodatkowo Ramki hodowlane). Delta uwzględnia cztery zakładki i usuwa wymaganie o trzech sekcjach.

## Decyzje (potwierdzone)

1. **Zestaw zakładek i domyślna zakładka (Grill me, 2026-12-16 — decyzja użytkownika):** cztery zakładki — „Matki reproduktorki” (domyślna), „Startery”, „Finishery”, „Ramki hodowlane”; każda dotychczasowa sekcja jako osobna zakładka, domyślnie pierwsza spójnie z domyślną „Lista serii” w Hodowli matek.
2. **Wzorzec wizualny:** pasek zakładek i style przycisków jak w widoku **Hodowla matek** (`qr-view-switcher`), z aktywną zakładką w kolorze akcentu i wariantami trybu ciemnego.
3. **Liczniki i etykiety:** licznik pozycji pokazywany w etykiecie zakładki; treść aktywnej zakładki zawiera dotychczasowy formularz i listę bez zwijania, chevronów i `ToggleSettingsSection`.
4. **Stan sesyjny:** aktywna zakładka w polu modelu sesji, bez zapisu do Firestore ani `localStorage`; powrót ze szczegółów zachowuje zakładkę, restart aplikacji resetuje do „Matki reproduktorki”.
5. **Brak zmian danych i uprawnień:** brak nowych pól dokumentów, kolekcji, indeksów, reguł i portów; istniejące ścieżki zapisu i usuwania zasobów bez zmian.

## Otwarte pytania

Brak pytań blokujących. Wszystkie pytania decyzyjne zostały rozstrzygnięte lub wynikają z istniejącego wzorca w kodzie (jak w `queen-rearing` i `ustawienia-pasiek-i-trutowisk-zakladki`).

## Checklist obszarów Grill me (ocena końcowa)

- **Zachowanie produktu i UX:** cztery zakładki zastępują kolejne zwijane sekcje; każda treść dostępna od razu po kliknięciu zakładki, domyślnie „Matki reproduktorki”; wygląd i przełączanie spójne z widokiem Hodowli matek. Bez pytań otwartych.
- **Model danych oraz Cloud Firestore:** bez zmian — nowy typ i pole wyłącznie w modelu Elm, brak nowych dokumentów, kolekcji i dekoderów.
- **Uprawnienia i bezpieczeństwo:** bez zmian — te same istniejące ścieżki zapisu/usuwania i reguły Firestore.
- **Przypadki brzegowe i stany błędów:** puste stany „Brak zasobów.” bez zmian; szkic formularza pozostaje w modelu przy przełączaniu zakładek (bez zapisu); powrót ze szczegółów wraca do tej samej zakładki; nieznany zasób w szczegółach bez zmian.
- **Offline, PWA, urządzenia mobilne i tryb ciemny (`dark:`):** przełączanie zakładek nie wymaga sieci i niczego nie zapisuje; pasek zawija się na 375 px; kolory aktywnej/nieaktywnej zakładki mają warianty `dark:`.
- **Wydajność oraz koszt odczytów i zapisów:** zero nowych odczytów/zapisów; dane zasobów są już w `model.queenRearingData`, przełączanie to zmiana jednego pola modelu.
- **Testy i kryteria akceptacji:** testy Elm (domyślna zakładka, przełączanie, liczniki, widoczność tylko aktywnej treści) i E2E (`resources.spec.js`, `export.spec.js` zaktualizowane o zakładki i asercje braku zwijanych sekcji); walidacja `make test_openspec` w trybie strict.
