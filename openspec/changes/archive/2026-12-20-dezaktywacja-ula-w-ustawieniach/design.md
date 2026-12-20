# Design — dezaktywacja ula w ustawieniach

## Context

Model `Hive` (`frontend/src/Types/Hive.elm`) nie ma pola aktywności. Todo dla uli generuje `Todo.HiveRules` na podstawie listy wszystkich uli z pasieki. Karty uli renderuje `hiveCardView` w `frontend/src/Views/PasieczyskoTowarowe.elm`. Ustawienia pasieczyska (`apiarySettingsView`) znajdują się w tym samym pliku, zakładka `CHSubViewSettings`. Zapisy hive idą przez porty `jsUpdateHive` / `jsUpdateHiveFull` w `frontend/src/js/hives.mjs` i `UpdateHiveField` w `frontend/src/Update/Hive.elm`. E2E state trzyma hive w `frontend/src/js/settings.mjs` / `hives.mjs`.

## Goals / Non-Goals

**Goals:**
- Dodać `isActive : Bool` do modelu `Hive` (domyślnie `true`)
- Przełącznik aktywności na końcu ustawień pasieczyska (zakładka Ustawienia), per ul
- Nieaktywny ul: brak todo, szara karta na liście, dostępny do wejścia i ponownej aktywacji
- Zapis przez istniejące porty, brak nowych kolekcji/reguł Firestore
- Brak migracji (brak pola = true)
- Tłumaczenia PL/EN

**Non-Goals:**
- Usuwanie danych ula przy deaktywacji
- Nowe kolekcje Firestore, indeksy, reguły bezpieczeństwa
- Zmiany w ulikach weselnych (tylko ule towarowe)
- Automatyczne deaktywowanie po czasie bezczynności

## Decisions

### 1. Gdzie przełącznik: zakładka Ustawienia pasieczyska
**Decision:** Przełącznik aktywności dla każdego ula znajduje się na końcu `apiarySettingsView` (zakładka „Ustawienia” w `PasieczyskoTowarowe.elm`), nie w globalnych Ustawieniach (`Views/Settings.elm`).

**Rationale:** Deaktywacja dotyczy konkretnego ula w konkretnej pasiece, więc najnaturalniej jest w ustawieniach tej pasieki obok listy uli. Globalne Ustawienia obsługują moduły i preferencje użytkownika, nie pojedyncze ule.

### 2. Pole w modelu: `isActive : Bool` w `Types/Hive.elm`
**Decision:** Dodać `isActive` bezpośrednio do aliasu `Hive`, a nie do osobnego słownika.

**Rationale:** Proste, additive, łatwe do dekodowania z Firestore. Brak pola w starych dokumentach = `true` (obsługa w dekoderze lub przy odczycie).

### 3. Todo: pomijanie w `Todo.HiveRules`
**Decision:** Na początku `hiveRules` dodać warunek `if not hive.isActive then []`.

**Rationale:** Najmniejsza zmiana — jedna linia na wejściu funkcji wyklucza wszystkie reguły todo dla nieaktywnego ula.

### 4. Wygląd: opacity w `hiveCardView`
**Decision:** W `hiveCardView` dodać klasę/styl `opacity-50` (lub odpowiedni kolor tła) gdy `not hive.isActive`, przy zachowaniu `onClick` i nawigacji.

**Rationale:** Karta pozostaje interaktywna (klikalna), ale wizualnie odróżniona.

### 5. Zapisy: istniejący port `jsUpdateHive`
**Decision:** Pole `isActive` aktualizowane przez `UpdateHiveField apiaryId hiveId "isActive" "true"/"false"` → `jsUpdateHive` z parsowaniem boolean (jak `hasSuper`, `varroaMonitoringEnabled`).

**Rationale:** Mechanizm już istnieje dla podobnych pól boolean; nie trzeba nowego portu.

### 6. Tworzenie nowego ula: `isActive = true`
**Decision:** W `jsCreateHive` dodać `isActive: true` (i w Elm nowy hive z `isActive = true`).

**Rationale:** Domyślnie każdy nowy ul jest aktywny.

## Risks / Trade-offs

| Risk | Mitigation |
|------|------------|
| Użytkownik zdezaktywuje ul z aktywnymi ostrzeżeniami varroa/pasyki pyłku — ostrzeżenia znikną z todo | To jest zamierzone działanie (brak powiadomień dla nieaktywnego ula); po aktywacji wracają |
| Merge z innymi zmianami dotykającymi `Types/Hive.elm` lub `PasieczyskoTowarowe.elm` | Pola additive, rebase przy merge |
| E2E testy zakładające aktywne ule | Dodać `isActive: true` w fixture'ach E2E; przetestować przełącznik |
| Ciemny motyw — słaba widoczność poszarzonej karty | Użyć `opacity-60` + jaśniejszy tekst, przetestować w obu motywach |

## Migration Plan

1. Dodać `isActive : Bool` do `Hive` w `Types/Hive.elm` z domyślną wartością `true` przy dekodowaniu
2. Dodać `isActive: true` w `jsCreateHive` (Elm i JS)
3. Obsłużyć `isActive` w `jsUpdateHive` (parsowanie boolean, jak istniejące pola boolean)
4. W `Todo.HiveRules.hiveRules` pominąć ule z `isActive = false`
5. W `hiveCardView` dodać wizualne poszarzenie dla `not hive.isActive`
6. W `apiarySettingsView` dodać listę uli z przełącznikami „Aktywny” na końcu ustawień pasieczyska
7. W `HiveDetail.elm` settingsView dodać przełącznik aktywności (opcjonalnie, dla spójności)
8. Dodać tłumaczenia PL/EN w `I18n/CommercialHives.elm`
9. Dodać testy Elm (todo pomija nieaktywne ule, karta poszara) i E2E (przełącznik w ustawieniach)
10. Uruchomić `make all_test`

Rollback: usunąć pole `isActive` z modelu i reverted zmiany w widokach; stare dokumenty bez pola działają jako aktywne.
