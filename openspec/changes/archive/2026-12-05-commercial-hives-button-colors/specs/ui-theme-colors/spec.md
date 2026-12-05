# Spec Delta

## MODIFIED Requirements

### Requirement: Zielona paleta interfejsu z wysokim kontrastem tekstu (Light i Dark)
Interfejs BeeLog MUST stosować spójną zieloną paletę z czytelnym kontrastem w obu motywach. Akcje tworzenia, zapisu i zatwierdzania SHALL używać zielonej roli głównej; akcje drugorzędne i anulujące — drugorzędnej lub neutralnej. Nawigacja SHALL stosować rolę specyficzną dla widoku, a domyślnie drugorzędną lub neutralną; nawigacja w widokach pasieczysk i uli SHALL używać roli głównej zgodnie z `apiary-views` i `commercial-hives-button-colors`. Rola MUST być rozpoznawalna także poza kolorem.

#### Scenario: Kontrast przycisków głównych i drugorzędnych w obu motywach
- **WHEN** użytkownik ogląda przyciski główne lub drugorzędne w trybie jasnym lub ciemnym (`dark:`)
- **THEN** tekst na przycisku ma wysoki kontrast względem tła (np. jasny tekst na głębokiej zieleni lub ciemny tekst na jasnym odcieniu `lime`), a stan `hover` oraz `focus` jest wyraźnie widoczny

#### Scenario: Powierzchnie i pola formularzy w spójnej palecie
- **WHEN** użytkownik korzysta z kart, paneli lub pól formularzy w trybie jasnym lub ciemnym
- **THEN** powierzchnie zachowują spójny kontrast z tekstem i etykietami, a aktywne pole formularza (`focus`) wyróżnia się spójnym zielonym/limonkowym obramowaniem lub pierścieniem

#### Scenario: Nawigacja z widoków pasiecznych i uli
- **WHEN** użytkownik korzysta z akcji nawigacji z widoku pasieczyska, ula towarowego lub szczegółów uliku weselnego
- **THEN** akcja używa ciemnozielonej roli głównej zgodnie z wymaganiami tych widoków
- **AND** nawigacja w widokach bez bardziej szczegółowej reguły pozostaje drugorzędna lub neutralna
