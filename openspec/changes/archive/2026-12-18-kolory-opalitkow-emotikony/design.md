# Design: Emotikony przy kolorach opalitków, nowy kolor czarny i "❗Brak matki"

## Kontekst architektoniczny

- Kolory opalitka przechowywane są w polu `queen.color` dokumentów uła/ulika (wartości tekstowe, np. "Zielony", "biały", "blue" — zależnie od źródła).
- Wyświetlanie odbywa się przez `t.localize <napis>` w widokach; `Translations` z `frontend/src/I18n.elm` łańcuchuje lokalizatory przez `chainLocalize`: najpierw lokalizator widoku (slice), potem `I18n.Common.localize`, na końcu `I18n.Errors.localizeErrors` — nienaleziony napis wraca niezmieniony (`frontend/src/I18n.elm:43-44, 99-118`).
- Obecnie `I18n.Common.localize` w gałęzi PL to funkcja tożsamości, więc w języku polskim kolory pokazują się bez emotek (np. "Zielony"). W gałęzi EN istnieją częściowe mapy (np. "Zielony" → "🟢 Green", "green" → "🟢 Zielony").
- Selektory koloru opalitka istnieją w `frontend/src/Views/HiveDetail.elm:256-260`, `frontend/src/Views/UlikDetail.elm:263-267`, `frontend/src/Views/Modals.elm:634-638` oraz w formularzu zasobów hodowlanych `frontend/src/Views/QueenRearingResources.elm:107` (opcje ["blue", "white", "yellow", "red", "green"]).
- `QueenRearingResources.markingColorLabel` (`frontend/src/Views/QueenRearingResources.elm:484-503`) mapuje lowercase EN kolory na napisy z emotkami; niedopasowane kolory wracają niezmienione.
- `Hive.Snapshot.opalitText` (`frontend/src/Hive/Snapshot.elm:113-118`) pokazuje kolor bez emotki i bez lokalizacji.

## Projektowane rozwiązanie

### 1. i18n — `I18n.Common` (PL i EN)

Dodać do mapy `localizeCommon`:

PL (galąź `polish`):
- "Biały" → "⚪ Biały"
- "Żółty" → "🟡 Żółty"
- "Czerwony" → "🔴 Czerwony"
- "Zielony" → "🟢 Zielony"
- "Niebieski" → "🔵 Niebieski"
- "Czarny" → "⚫ Czarny"
- "Nie / Czarny opalitek" → "❗Brak matki"

EN (gałąź `english`):
- "Czarny" → "⚫ Black"
- "Nie / Czarny opalitek" → "❗ No queen"

Pozostałe istniejące mapy kolorów w gałęzi EN pozostają bez zmian. Dzięki `chainLocalize` wszystkie widoki, których własny lokalizator nie mapuje danego napisu, otrzymają emotkę automatycznie.

### 2. i18n — `I18n.HiveDetail` (EN)

Zaktualizować mapę: "Nie / Czarny opalitek" → "❗ No queen" (własny lokalizator widoku ma pierwszeństwo przed Common).

### 3. Selektory koloru w widokach

Dodać opcję w każdym selektorze:
`option [ value "Czarny", selected (<model>.color == "Czarny") ] [ text (t.localize "Czarny") ]`
- `frontend/src/Views/HiveDetail.elm` (kolor matki uła towarowego),
- `frontend/src/Views/UlikDetail.elm` (kolor matki uлика),
- `frontend/src/Views/Modals.elm` (kolor w modaluZaopalitkuj / poddanie matki).

### 4. Zasoby hodowlane (`QueenRearingResources`)

- Do listy opcji selektora `markingColor` dodać `"black"`.
- Rozszerzyć `markingColorLabel`: "black" / "czarny" → "⚫ Czarny" oraz lowercase PL ("biały", "żółty", "czerwony", "zielony", "niebieski", "czarny") → odpowiedniki z emotkami; pozostałe wartości zwracane niezmienione.

### 5. Zrzut stanu ula (`Hive.Snapshot`)

`opalitText` przy obecnym opalitku: "Tak (Kolor: <emotka> <kolor>, Nr: <numer>)" z mapą kolorów analogiczną do punktu 4 (obsługa lowercase PL/EN i tytułów).

### 6. Brak zmian w modelu, danych i uprawnieniach

Brak nowych pól `Model`/`Msg`, brak nowych kolekcji/indeksów, brak zmian w `firestore.rules`, brak migracji — zmiana wyłącznie prezentacyjna i i18n.

## Przypadki brzegowe i błędy

- Wartość koloru spoza mapy (np. legacy "zielony" w formacie nieobsługiwanym) — wyświetlana bez emotki (fallback tożsamości), bez błędu.
- `hasOpalit = False` — pokazuje się "❗Brak matki", nie "⚫ Czarny"; kolor czarny wymaga `hasOpalit = True` i wybrania "Czarny" w selektorze.
- Tryb ciemny/jasny i dostępność — bez zmian (emotki są częścią tekstu opcji, kontrast nienaruszony).

## Strategia weryfikacji

- `make elm_test` — `LanguageTest` uwzględnia nowe mapy (PL i EN) oraz zaktualizowaną etykietę hiveDetail.
- `make test_openspec` (strict) — walidacja artefaktów OpenSpec.
- `make e2e_test` — zaktualizowane asercje z kolorami z emotkami (`cross-view-data-sync.spec.js`, `ulik-detail.spec.js`); jeśli Playwright niedostępne w środowisku, asercje zsynchronizowane z kodem ręcznie.
