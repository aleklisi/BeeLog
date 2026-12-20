## ADDED Requirements

### Requirement: Historia ulika tylko w buforze dokumentu
Zmiana stanu ulika SHALL aktualizować wyłącznie ograniczony bufor historii w dokumencie i SHALL NOT zapisywać dokumentów w podkolekcji `hives/{id}/history`. Pomysły: usunąć `persistHistory`, `historyKey`, `writtenHistoryKeys` i wywołanie w `jsUpdateUlikFull`; zachować `maxUlikHistoryLimit`; testy granic 0/40/41; opcjonalny cleanup w `--dry-run`.

#### Scenario: Brak zapisów do podkolekcji historii
- **WHEN** użytkownik zmienia stan ulika
- **THEN** aplikacja aktualizuje wyłącznie bufor historii w dokumencie ulika
- **AND** nie tworzy dokumentów w podkolekcji `hives/{id}/history`

#### Scenario: Ograniczenie bufora historii
- **WHEN** historia przekracza `maxUlikHistoryLimit` (domyślnie 40)
- **THEN** dokument zachowuje wyłącznie najnowsze wpisy w limicie
- **AND** starsze wpisy nie są dopisywane do osobnej podkolekcji
