# Design: Zakładki widoku głównego i ustawień w karcie ulika weselnego

## Kontekst architektoniczny

- `Views.UlikDetail.elm` obecnie renderuje oś czasu, stan/akcje, podsumowanie i historię, a poniżej jedną zwijaną sekcję „Ustawienia" (`Ui.collapsibleSection` z `ToggleHiveSection "settings"` i `expandedHiveSections`).
- `HiveDetailView` używa wzorca zakładek: typ `HiveDetailTab` w `Types.Core.elm:125`, pole `hiveDetailTab` w modelu (`Types.Core.elm:330`), komunikat `SetHiveDetailTab` (`Types.Core.elm:582`), pasek `hiveDetailTabsBar` w `Views/HiveDetail.elm:178` oraz reset zakładki przy ponownym otwarciu karty (`Update/Hive.elm`).
- Zakładki podwidoków (`CommercialHiveSubView`, `MatingSubView`) w `Types.Core.elm:114-123` są dodatkowym wzorcem podziału widoku na zakładki.

## Projektowane rozwiązanie

### 1. Typ zakładki i stan sesyjny

- Nowy typ `UlikDetailTab = MainTab | SettingsTab` (lub ponowne użycie wzorca `HiveDetailTab` z ograniczeniem do dwóch zakładek dla ułika).
- Pole modelu, np. `ulikDetailTab : UlikDetailTab`, z wartością domyślną `MainTab`.
- Komunikat `SetUlikDetailTab UlikDetailTab` zmieniający wyłącznie stan sesyjny (bez zapisu).
- Przy otwarciu karty ułika (i przy ponownym otwarciu tego samego ułika) aktywna zakładka resetuje się do `MainTab`.

### 2. Pasek zakładek

- Pasek pod nagłówkiem strony, nad treścią: przyciski „Widok główny" i „Ustawienia", wspólna klasa zakładek (wzorzec `ui-tabs`/`ui-tab` z `Ui.Components`), `aria-selected`, widoczny fokus, cel ≥ 44 px, zawijanie na wąskich ekranach.
- Tylko treść aktywnej zakładki jest renderowana.

### 3. Zawartość zakładek

- **Widok główny:** oś czasu cyklu matki, aktualny stan z przyciskami zmian stanu, podsumowanie dat/opalitka, link NFC? Nie — link NFC pozostaje w ustawieniach; główny widok zawiera operacyjne podsumowanie i historię.
- **Ustawienia:** pola konfiguracyjne z dotychczasowej zwijanej sekcji: nazwa/typ ułika, spodziewany termin wygryzienia, spodziewany termin unasiennienia, data podłożenia matki, rasa/linia matki, opalitek, link NFC. Przejście między polami nie wymaga osobnego przycisku Zapisz (zapis per pole przez istniejące ścieżki).

### 4. i18n, dostępność i responsywność

- Etykiety PL/EN: „Widok główny" / „Main view", „Ustawienia" / „Settings".
- Przyciski zakładek z `aria-selected`, obsługa Enter/Space, widoczny fokus, obszar aktywacji ≥ 44 px.
- Tryb jasny i ciemny (`dark:`), zgodny z istniejącą paletą ulików weselnych.

### 5. Dane i bezpieczeństwo

- Brak nowych kolekcji, dokumentów, indeksów ani zmian w `firestore.rules`; zapis przez istniejące ścieżki (`UpdateUlikField`).

## Strategia weryfikacji

- `make elm_test` dla logiki przełączania zakładek i resetu przy ponownym otwarciu karty.
- `make e2e_test` dla przełączania zakładek,_renderowania tylko aktywnej treści, braku zapisu przy przełączaniu i resetu po ponownym otwarciu.
- `make test_openspec` w trybie strict dla walidacji specyfikacji; `#TO_REVIEW` zdjęte po spełnieniu Definition of done.
