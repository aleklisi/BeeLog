# Hive Note TODO Tag

## Why

Użytkownik chce oznaczyć ul jako wymagający działania, gdy dowolna jego notatka ma tag TODO / „Do zrobienia”. Oznaczenie powinno być widoczne na karcie ula (wykrzyknik) i ul powinien pojawiać się na liście zadań do zrobienia.

## What Changes

- Dodanie standardowego tagu `todo` („Do zrobienia”) do zestawu tagów notatek uli towarowych, z własnym kolorem (np. pomarańczowy).
- Gdy ul ma co najmniej jedną notatkę z tagiem `todo`, karta ula jest oznaczana wykrzyknikiem sygnalizującym, że jest coś do zrobienia.
- Ul taki pojawia się na liście zadań do zrobienia (widok Todo).

## Capabilities

### New Capabilities

- `hive-note-todo-tag`: tag TODO na notatkach i oznaczenie ula wykrzyknikiem oraz wpis na liście do zrobienia.

### Modified Capabilities

- `hive-note-tagging`: dodanie tagu `todo` do listy tagów standardowych.
- `ui-ux-hive-detail`: oznaczenie karty ula wykrzyknikiem.
- `ui-ux-todo-view`: wpisy generowane z tagu TODO.

## Impact

- Affected code: frontend Elm (typy, dekodery, widoki), testy jednostkowe i E2E.
- Data: brak migracji; brak pola `tags` = pusta lista.

## Decisions

1. Tag `todo` jest jednym ze standardowych tagów, dodawanym jak pozostałe (przycisk `#` na karcie notatki).
2. Oznaczenie wykrzyknikiem pojawia się, gdy co najmniej jedna notatka ula ma tag `todo`.
3. Ul pojawia się na liście do zrobienia z wpisem wskazującym notatkę/tag TODO.

## Non-goals

- Brak automatycznego usuwania oznaczenia po wykonaniu (użytkownik usuwa tag z notatki).
- Brak innych encji (tylko ule towarowe).
