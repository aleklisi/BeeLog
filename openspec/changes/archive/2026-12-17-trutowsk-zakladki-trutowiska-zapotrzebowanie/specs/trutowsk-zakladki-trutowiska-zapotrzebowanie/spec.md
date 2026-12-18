# Spec: Zakładki Trutowiska / Zapotrzebowanie w widoku trutowsk

## ADDED Requirements

### Requirement: Zakładki Trutowiska i Zapotrzebowanie w widoku listy trutowsk
Widok listy trutowsk SHALL wyświetlać dwie zakładki: „Trutowiska” (lista kart pasieczysk/trutowisk) oraz „Zapotrzebowanie” (formularz obliczania zapotrzebowania na matki z wynikami), zastępujące dotychczasową zwijaną sekcję „Zapotrzebowanie”.

#### Scenario: Dwie zakładki widoczne na widoku listy trutowsk
- **WHEN** user otwiera widok listy trutowsk
- **THEN** widoczne są zakładki „Trutowiska” i „Zapotrzebowanie” (`data-testid="trutowsk-tab-trutowiska"` i `"trutowsk-tab-zapotrzebowanie"`)
- **AND** nie ma już zwijanej sekcji `collapsibleSection` „Zapotrzebowanie”

#### Scenario: Domyślnie aktywna zakładka Trutowiska
- **WHEN** user otwiera widok listy trutowsk
- **THEN** aktywna jest zakładka „Trutowiska” i wyświetlana jest lista kart pasieczysk
- **AND** zakładka „Zapotrzebowanie” jest niewidoczna

#### Scenario: Przełączanie na zakładkę Zapotrzebowanie
- **WHEN** user klika zakładkę „Zapotrzebowanie”
- **THEN** aktywna staje się zakładka „Zapotrzebowanie” i wyświetlany jest formularz zapotrzebowania (liczba matek, tryb, przycisk Wyszukaj)
- **AND** lista kart pasieczysk jest ukryta

#### Scenario: Przełączanie z powrotem na zakładkę Trutowiska
- **WHEN** user po przejściu na zakładkę „Zapotrzebowanie” klika zakładkę „Trutowiska”
- **THEN** aktywna staje się zakładka „Trutowiska” i wyświetlana jest lista kart pasieczysk
- **AND** formularz zapotrzebowania jest ukryty

#### Scenario: Nawigacja z wyniku zapotrzebowania do szczegółów ula
- **WHEN** user w zakładce „Zapotrzebowanie” wykonuje wyszukiwanie i klika wynik
- **THEN** aplikacja nawiguje do widoku `UlikDetailView` dla danego ula weselnego

## MODIFIED Requirements

### Requirement: Sekcja zapotrzebowania jako zakładka (zastępuje zwijaną sekcję)
Formularz zapotrzebowania (liczba matek, tryb wyszukiwania, grupuj po trutowiskach, uwzględnij PUNC, wyniki) SHALL być renderowany w zakładce „Zapotrzebowanie” bez otoczki zwijanej sekcji (`collapsibleSection`) i bez chevrona.

#### Scenario: Formularz zapotrzebowania w zakładce bez zwijania
- **WHEN** user jest w zakładce „Zapotrzebowanie”
- **THEN** formularz zapotrzebowania jest widoczny od razu, bez konieczności rozwijania sekcji
- **AND** nie ma przycisku/etykiety zwijania sekcji

### Requirement: Zakładka Trutowiska zawiera listę pasieczysk
Zakładka „Trutowiska” SHALL wyświetlać listę kart pasieczysk (z stanami ładowania i pustym), przy czym nagłówek strony i przycisk „Dodaj pasieczysko” pozostają nad paskiem zakładek. Filtry stanu ulików i paginacja „Pokaż więcej” należą do widoku listy ulików pojedynczego trutowiska i nie są częścią tej zakładki.

#### Scenario: Zakładka Trutowiska pokazuje karty pasieczysk
- **WHEN** user jest w zakładce „Trutowiska”
- **THEN** wyświetlane są karty pasieczysk
- **AND** formularz zapotrzebowania jest ukryty
