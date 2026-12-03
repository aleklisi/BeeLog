# Design: Integracja z Trello dla Hodowli Matek Pszczelich (Darmowy Plan Trello)

## Context

Moduł hodowli matek w BeeLog wymaga integracji z Trello przy założeniu korzystania **wyłącznie z darmowego planu (Free Tier)**. Oznacza to rezygnację z płatnych dodatków (np. Custom Fields) na rzecz wbudowanych darmowych funkcji.

## Goals / Non-Goals

**Goals:**
- Wykorzystać wyłącznie darmowe elementy Trello: karty, listy, etykiety, opis karty, termin (Due Date) oraz checklisty.
- Umieścić wszystkie dane liczbowe (liczba larw, przyjęcia, wygryzienia) w czytelnym formacie w **opisie karty**.
- Umożliwić przenoszenie karty między darmowymi listami Trello poprzez darmowe wywołania API w miarę postępu serii w BeeLog.

**Non-Goals:**
- Używanie płatnych Power-Ups (np. Custom Fields, zaawansowane automatyzacje Butler przekraczające darmowe limity).

## Decisions

- **Dane serii w opisie**: Zamiast pól niestandardowych, opis karty zawiera sformatowany blok danych (data szczepienia, starter, finisher, cieplarka, wskaźnik przyjęć).
- **Checklista z datami**: Standardowa darmowa checklista Trello zawierająca kroki w formacie `[DD/MM/YYYY] - <Czynność>`.
- **Etykiety**: Standardowe etykiety Trello dla ról i uli.
- **Termin karty**: Data wygryzienia serii.

## Risks / Trade-offs

- Brak dedykowanych pól numerycznych Trello -> rozwiązane poprzez czytelny tekst w opisie karty, co jest w 100% darmowe i uniwersalne.
