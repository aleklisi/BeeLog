# Commercial Hive Note Tagging

## Why

Notatki uli towarowych zawierają powtarzane kategorie wizyt — leczenie warrozy, karmienie, obecność matki, przegląd, leczenie. Bez tagów użytkownik nie może szybko odfiltrować np. samego leczenia albo przeglądu. Korekta z 2026-12-11 zawęża zakres: rezygnujemy z tagów własnych i tagu „Inne” oraz upraszczamy interakcję do obsługi istniejącej notatki.

## What Changes

- Notatki zyskują opcjonalną listę tagów standardowych zapisywanych w istniejącym dokumencie notatki. Dostępnych jest **pięć** tagów, każdy z własnym kolorem:
  - `warroza` — Warroza (czerwony)
  - `karmienie` — Karmienie (ciemnozielony)
  - `matka` — Matka (jasnoniebieski)
  - `przeglad` — Przegląd (żółty)
  - `leczenie` — Leczenie (niebieski)
- Brak tagów własnych: użytkownik nie wpisuje dowolnego tekstu tagu.
- Tag do notatki można dodać **dopiero, gdy notatka istnieje**: na karcie notatki przycisk `#` otwiera listę tagów dostępnych do dodania (standardowe tagi jeszcze nieobecne na notatce); kliknięcie tagu z listy dodaje go od razu, a przycisk `X` zamyka listę. Kliknięcie chipa tagu na notatce usuwa ten tag.
- Przy tworzeniu notatki i w trybie edycji tekstu tagów nie ustawia się.
- Lista notatek w sekcji „Notatki” karty ula ma opcjonalny pasek filtrów po jednym tagu standardowym (albo „Wszystkie”).
- Brak migracji Firestore: brak pola `tags` w dokumencie notatki oznacza pustą listę; reguły i indeksy bez zmian.
- Poprzednie decyzje o tagach własnych, tagu „Inne” oraz edytorze w formularzu tworzenia/edycji notatki są zastąpione decyzjami poniżej (historia w `notes_and_questions.md`).

## Capabilities

### Modified Capabilities

- `hive-note-tagging`: lista tagów standardowych z kolorami na notatkach ula towarowego, dodawanie/usuwanie wyłącznie na istniejącej notatce (przycisk `#` i picker, klik chipa usuwa), lista filtrów.
- `ui-ux-hive-detail`: układ sekcji „Notatki” — przycisk `#`, picker tagów z przyciskiem `X`, kolorowe chipy, pasek filtrów, dostępność.

## Impact

- Affected code: `frontend/src/Types/Core.elm`, `frontend/src/Types/Decoders.elm`, `frontend/src/Notes/Tags.elm`, `frontend/src/Main.elm`, `frontend/src/Views/HiveDetail.elm`, `frontend/src/I18n.elm`, `frontend/src/index.js`, `frontend/src/styles.css`, testy jednostkowe i E2E.
- Data: opcjonalna lista `tags` w istniejącym dokumencie notatki; bez nowej kolekcji, bez zmian reguł i indeksów Firestore.
- BREAKING (UX): usuwa dodawanie tagów własnych i tag „Inne” z interfejsu; istniejące w danych tagi spoza listy standardowej pozostają wyświetlane neutralnie i można je usunąć kliknięciem chipa.

## Decisions

1. Jedynie pięć tagów standardowych; brak tagów własnych i brak tagu „Inne” (decyzja użytkownika, 2026-12-11; zastępuje decyzję o tagach własnych z wcześniejszego zakresu).
2. Kolory tagów: Warroza czerwony, Karmienie ciemnozielony, Matka jasnoniebieski, Przegląd żółty, Leczenie niebieski — tekst chipa czytelny w trybie jasnym i ciemnym.
3. Tagi dodaje się wyłącznie do istniejącej notatki przyciskiem `#` otwierającym picker; kliknięcie opcji dodaje tag od razu (bez osobnego zapisu formularza), przycisk `X` zamyka picker. Przy tworzeniu i edycji tekstu notatki edytora tagów nie ma.
4. Kliknięcie chipa tagu na karcie notatki usuwa ten tag (i zapisuje zmianę). Filtrowanie listy odbywa się przez pasek filtrów, nie przez chip na karcie.
5. Picker pozostaje otwarty po dodaniu tagu (dodana opcja znika z listy), aż użytkownik kliknie `X`; przyciski `#`/`X` mają stany `aria-expanded`/etykiety dostępne z klawiatury.
6. Limit maksymalnie 5 tagów na notatkę wynika z liczby tagów standardowych; wykraczające dane legacy (tagi własne/`inne` z wcześniejszej wersji) wyświetlane neutralnie, bez wymuszania migracji.

## Non-goals

- Brak tagów własnych i pola tekstowego tagu.
- Brak tagu „Inne”.
- Brak tagów na innych encjach (pasieczyska, ule, rodziny, historie), brak nowej kolekcji, brak wyszukiwarki pełnotekstowej, brak filtrów wielotagowych i alfabetu edit distance.
