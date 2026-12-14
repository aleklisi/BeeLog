# Settings and User

## Purpose
Manages application settings grouped into sections, user profile data, and optional feature flags.

## Requirements

### Requirement: Sectioned Settings and Feature Toggles
Settings SHALL be organized into six sections (General, Commercial Apiaries, Varroa Monitoring, Mating Apiaries, Queen Rearing, and Public Beekeeper Profile) with information tooltips, user email display, existing configuration options, independent optional feature toggles, and queen-rearing defaults for graft count and schedule durations. All section headings, labels, button text, and tooltips SHALL be rendered in the currently selected language.

#### Scenario: Configuration and Sections
- **WHEN** a user accesses settings
- **THEN** options MUST be grouped into six sections (General, Commercial Apiaries, Varroa Monitoring, Mating Apiaries, Queen Rearing, and Public Beekeeper Profile) with information tooltips, independent optional feature toggles, user email display, the existing parameters for hatching-to-mating days (1-30) and max history events (10-60), and queen-rearing defaults for graft count, starter duration (1-10 days), isolation day, and emergence day.
- **AND** the Public Beekeeper Profile section MUST expose its own collapse/expand control before the General section.

#### Scenario: Persist queen-rearing visibility
- **GIVEN** queen rearing is available
- **WHEN** a user enables or disables its setting and signs in again
- **THEN** the selected value is restored for that user and does not change the mating-apiary or commercial-apiary settings

#### Scenario: Load settings created before the queen-rearing option
- **GIVEN** a user has saved settings that do not contain a queen-rearing value
- **WHEN** the application loads those settings
- **THEN** queen rearing defaults to disabled and the existing settings are preserved

#### Scenario: Disable a module without deleting its data
- **GIVEN** an optional module has saved user data
- **WHEN** the user disables that module
- **THEN** the module is hidden from primary navigation and its saved data remains available if the module is re-enabled

#### Scenario: Settings screen in English
- **GIVEN** the language is set to English
- **WHEN** a user opens Settings
- **THEN** all section titles, field labels, button labels, placeholder text, and tooltip strings MUST appear in English

#### Scenario: Settings screen in Polish
- **GIVEN** the language is set to Polish
- **WHEN** a user opens Settings
- **THEN** all section titles, field labels, button labels, placeholder text, and tooltip strings MUST appear in Polish

### Requirement: Collapsible Settings Sections
Each settings section SHALL be independently collapsible and expandable by the user.

#### Scenario: Default State — All Sections Collapsed
- **WHEN** a user opens the Settings screen
- **THEN** all six sections MUST be collapsed, only their headers visible, and their content MUST NOT be visible or present until expanded.

#### Scenario: Collapsing a Section
- **WHEN** a user clicks the toggle button (∧) of an expanded section
- **THEN** that section's content MUST be hidden and the button icon MUST change to ∨.

#### Scenario: Expanding a Collapsed Section
- **WHEN** a user clicks the toggle button (∨) of a collapsed section
- **THEN** that section's content MUST become visible and the button icon MUST change to ∧.

#### Scenario: Section Header Accessibility
- **WHEN** a section header button is rendered
- **THEN** it MUST carry an `aria-expanded` attribute set to `"true"` when expanded and `"false"` when collapsed.

### Requirement: Language Selection Setting
The application SHALL support two UI languages — Polish (`pl`, default) and English (`en`) — selectable by the user in Settings.

#### Scenario: Default language on first load
- **GIVEN** a new user has never configured a language
- **WHEN** the application loads
- **THEN** Polish is used for all displayed strings

#### Scenario: Language selector is visible in Settings
- **GIVEN** a user is on the Settings screen
- **WHEN** the General section is displayed
- **THEN** a language selector control MUST be visible with options "Polski" and "English", and the current language MUST be pre-selected
- **AND** the selector MUST be rendered with `data-testid="language-select"`

#### Scenario: Switching to English
- **GIVEN** the application is in Polish
- **WHEN** the user selects "English" from the language selector
- **THEN** all visible UI strings switch to English immediately (without page reload)
- **AND** navigation items, button labels, section headings, placeholders, and tooltips are all displayed in English

#### Scenario: Switching back to Polish
- **GIVEN** the application is in English
- **WHEN** the user selects "Polski" from the language selector
- **THEN** all visible UI strings switch back to Polish immediately

#### Scenario: Language choice is persisted in Firestore
- **GIVEN** the user has selected English
- **WHEN** the user signs out and signs back in
- **THEN** the application loads in English

#### Scenario: Language choice is applied before Firestore responds
- **GIVEN** the user previously chose English
- **WHEN** the page is refreshed
- **THEN** the UI is in English from the moment the page renders (using `localStorage` key `beelog_language`)

#### Scenario: Legacy settings without a language field
- **GIVEN** a user's Firestore settings document does not contain a `language` field
- **WHEN** the application loads those settings
- **THEN** language defaults to Polish and all other settings are preserved unchanged

### Requirement: Translated View Strings Across All Views
Every user-visible string in the application (headings, labels, buttons, placeholders, error/success messages, tooltips, navigation items, modal titles, table headers) SHALL reflect the active language.

#### Scenario: Apiary list in English
- **GIVEN** the language is set to English
- **WHEN** the apiary list is displayed
- **THEN** "Twoje Pasieczyska" appears as "Your Apiaries", "Filtruj typ:" as "Filter by type:", "+ Dodaj Pasieczysko" as "+ Add Apiary", and so on for all labels in that view

#### Scenario: Hive detail in English
- **GIVEN** the language is set to English
- **WHEN** a hive detail screen is displayed
- **THEN** all field labels (queen, frame type, super, etc.), button text, and section headings appear in English

#### Scenario: No untranslated string remains in any view
- **GIVEN** the language is set to English
- **WHEN** any view is displayed
- **THEN** no Polish string is visible (every hard-coded Polish literal has been replaced with a translation key)

### Requirement: I18n Translation Module
The application SHALL provide complete Polish and English translations for every user-visible string, and render each string in the active language.

#### Scenario: All keys present in both languages
- **GIVEN** the application's translations
- **WHEN** either supported language is active
- **THEN** every user-visible string has a non-empty translation in that language

#### Scenario: Translations are consistently applied
- **GIVEN** the application is displaying user-visible text
- **WHEN** a view renders a string
- **THEN** it uses the translation for the active language, except for proper nouns, brand names like "BeeLog", and technical identifiers

### Requirement: Consistent Numeric Settings Controls
Numeric settings across all settings sections SHALL use a consistent visual treatment, including equivalent sizing, spacing, alignment, and readable contrast in light and dark modes.

#### Scenario: Compare schedule values across sections
- **WHEN** a user views numeric settings for hatching-to-mating days and queen-rearing schedule values
- **THEN** the numeric inputs use the same visual dimensions and control styling while retaining their existing labels and validation ranges

#### Scenario: View numeric settings in dark mode
- **GIVEN** dark mode is enabled
- **WHEN** a user views a numeric settings control
- **THEN** its text, background, border, and focus state remain legible against the surrounding interface

### Requirement: Consistent Optional Module Toggles
Optional module toggles in Settings SHALL use the same single-row layout and control presentation across all sections.

#### Scenario: Compare module toggles across sections
- **WHEN** a user views the commercial apiaries, mating apiaries, and queen-rearing settings
- **THEN** each module toggle and its label appear together in a consistent single-row layout

#### Scenario: Toggle a module without affecting other settings
- **WHEN** a user changes one module toggle
- **THEN** only that module's setting changes and its existing persistence behavior is preserved

### Requirement: Varroa monitoring global toggle
Ustawienia SHALL zawierać przełącznik „Włącz monitorowanie warrozy” we własnej, niezależnie zwijanej sekcji „Monitorowanie warrozy”, renderowanej bezpośrednio po sekcji „Pasieczyska towarowe”, domyślnie wyłączony. Wartość SHALL być zapisywana w `users/{uid}` i przywracana po zalogowaniu. Brak pola w starszych ustawieniach SHALL oznaczać `false`. Gdy moduł pasieczysk towarowych jest wyłączony, przełącznik SHALL być nieaktywny z wyjaśnieniem, a jego zapisana wartość SHALL NOT się zmieniać.

#### Scenario: Default off
- **GIVEN** użytkownik nie ma zapisanego ustawienia monitorowania warrozy
- **WHEN** otworzy Ustawienia
- **THEN** przełącznik „Włącz monitorowanie warrozy” jest wyłączony
- **AND** nagłówek sekcji „Monitorowanie warrozy” nadal jest widoczny (domyślnie zwinięty), a przełącznik nie znajduje się w sekcji „Pasieczyska towarowe”

#### Scenario: Persist the global toggle
- **WHEN** użytkownik włączy monitorowanie warrozy i zaloguje się ponownie
- **THEN** przełącznik pozostaje włączony
- **AND** inne ustawienia pasieczysk towarowych nie zmieniają się

#### Scenario: Commercial module disabled
- **GIVEN** moduł pasieczysk towarowych jest wyłączony
- **WHEN** użytkownik otworzy Ustawienia
- **THEN** przełącznik monitorowania warrozy jest nieaktywny
- **AND** widok wyjaśnia, że najpierw trzeba włączyć pasieczyska towarowe
- **AND** zapisana wartość przełącznika pozostaje bez zmian

#### Scenario: Legacy settings
- **GIVEN** ustawienia użytkownika nie zawierają pola monitorowania warrozy
- **WHEN** aplikacja je wczyta
- **THEN** monitorowanie jest wyłączone
- **AND** pozostałe ustawienia są zachowane bez zmian

### Requirement: Varroa threshold editor in settings
Sekcja „Monitorowanie warrozy” w Ustawieniach SHALL zawierać pod przełącznikiem blok „Bezpieczne progi porażenia na kolejne miesiące” z dwiema niezależnie zwijanymi tabelami — po jednej na metodę. Każda tabela SHALL mieć kolumny „Miesiąc”, „Poziom bezpieczny”, „Poziom alarmowy” i dziewięć wierszy marzec–listopad. Pola SHALL być nieaktywne przy wyłączonym monitorowaniu, z wyjaśnieniem przyczyny.

#### Scenario: Open the thresholds editor
- **GIVEN** globalne monitorowanie warrozy jest włączone
- **WHEN** użytkownik rozwinie sekcję „Monitorowanie warrozy” w Ustawieniach
- **THEN** pod przełącznikiem widzi blok „Bezpieczne progi porażenia na kolejne miesiące”
- **AND** blok zawiera dwie zwinięte tabele: „Naturalny osyp (szt./dzień)” i „Test pudrowy (roztocze na 100 pszczół, %)”
- **AND** blok informuje, że wartości są wspólne dla wszystkich pasieczysk i orientacyjne
- **AND** blok jest domyślnie zwinięty razem z całą sekcją

#### Scenario: Expand one method table
- **GIVEN** blok progów jest widoczny, a obie tabele są zwinięte
- **WHEN** użytkownik rozwinie tabelę „Naturalny osyp”
- **THEN** tabela pokazuje dziewięć wierszy (marzec–listopad) i trzy kolumny: „Miesiąc”, „Poziom bezpieczny”, „Poziom alarmowy”
- **AND** tabela „Test pudrowy” pozostaje zwinięta
- **AND** po zwinięciu i ponownym rozwinięciu sekcji stan tabel wraca do domyślnego (zwinięte)

#### Scenario: Monitoring disabled
- **GIVEN** globalne monitorowanie warrozy jest wyłączone
- **WHEN** użytkownik rozwinie sekcję „Monitorowanie warrozy”
- **THEN** pola progów są nieaktywne
- **AND** widok wyjaśnia, że progi można edytować po włączeniu monitorowania warrozy
- **AND** zapisane wartości pozostają bez zmian

#### Scenario: Commercial module disabled
- **GIVEN** moduł pasieczysk towarowych jest wyłączony
- **WHEN** użytkownik otworzy Ustawienia
- **THEN** blok progów pozostaje nieaktywny wraz z przełącznikiem monitorowania
- **AND** widok wyjaśnia zależność od modułu pasieczysk towarowych

### Requirement: Threshold editing with draft and validation
Pola progów SHALL edytować lokalny szkic i SHALL NOT zapisywać zmian natychmiast. „Zapisz progi” SHALL walidować wszystkie 36 wartości i zapisywać je jednym zapisem; „Przywróć domyślne” SHALL wypełniać tylko szkic. Walidacja SHALL wymagać liczby nieujemnej, akceptować przecinek, ograniczać test pudrowy do 0–100%, osyp do 0–1000 i wymagać bezpieczny ≤ alarmowy. Niepoprawny szkic SHALL NOT zostać zapisany.

#### Scenario: Save valid thresholds
- **GIVEN** użytkownik zmienił próg bezpieczeństwa dla czerwca (osyp) z `2` na `2,5` i próg alarmowy pozostawił `3`
- **WHEN** użytkownik kliknie „Zapisz progi”
- **THEN** wszystkie 36 wartości zostają zapisane jednym zapisem w `users/{uid}.varroaThresholds`
- **AND** widok pokazuje potwierdzenie zapisu
- **AND** po ponownym zalogowaniu lub odświeżeniu strony tabele pokazują zapisane wartości

#### Scenario: Reject safe threshold above alarm threshold
- **GIVEN** próg bezpieczeństwa dla lipca (test pudrowy) wynosi `3`, a alarmowy `2`
- **WHEN** użytkownik kliknie „Zapisz progi”
- **THEN** aplikacja pokazuje błąd przy tym wierszu i nie zapisuje żadnej wartości
- **AND** zapisane wcześniej progi pozostają bez zmian

#### Scenario: Reject empty or non-numeric value
- **WHEN** użytkownik wyczyści pole progu albo wpisze tekst
- **THEN** aplikacja pokazuje błąd przy polu
- **AND** nie zapisuje szkicu

#### Scenario: Reject out-of-range value
- **WHEN** użytkownik wpisze `120` w polu testu pudrowego albo wartość ujemną
- **THEN** aplikacja pokazuje błąd walidacji
- **AND** nie zapisuje szkicu

#### Scenario: Decimal comma
- **WHEN** użytkownik wpisze `0,5` jako próg
- **THEN** szkic przyjmuje wartość `0.5`
- **AND** po zapisie i odświeżeniu pole pokazuje `0,5` w polskiej lokalizacji

#### Scenario: Restore defaults without saving
- **GIVEN** użytkownik ma zapisane własne progi
- **WHEN** użytkownik kliknie „Przywróć domyślne”
- **THEN** szkic wypełnia się wartościami domyślnymi
- **AND** zapisane progi pozostają bez zmian do momentu kliknięcia „Zapisz progi”

#### Scenario: Unsaved draft is discarded on reload
- **GIVEN** użytkownik zmienił pola, ale nie kliknął „Zapisz progi”
- **WHEN** użytkownik odświeży stronę
- **THEN** tabele pokazują ostatnio zapisane wartości
- **AND** niezapisany szkic nie jest przywracany

### Requirement: Threshold editor accessibility and localization
Tabele progów SHALL być dostępne z klawiatury, SHALL mieć opisowe etykiety pól (`aria-label` zawierający miesiąc, metodę i poziom), SHALL być czytelne w trybie jasnym i ciemnym oraz SHALL działać na szerokości 375 px bez poziomego przewijania strony. Wszystkie etykiety, przyciski, komunikaty i błędy SHALL być przetłumaczone na polski i angielski.

#### Scenario: Keyboard and screen reader access
- **WHEN** użytkownik porusza się po bloku progów klawiaturą lub czytnikiem ekranu
- **THEN** każde pole ma etykietę identyfikującą metodę, miesiąc i poziom
- **AND** przyciski mają widoczny fokus i czytelne nazwy

#### Scenario: Mobile width
- **GIVEN** szerokość ekranu wynosi 375 px
- **WHEN** użytkownik otworzy blok progów
- **THEN** tabele mieszczą się w szerokości ekranu bez poziomego przewijania strony
- **AND** wartości są nadal edytowalne

#### Scenario: English interface
- **GIVEN** aktywny jest język angielski
- **WHEN** użytkownik otworzy blok progów
- **THEN** nazwy metod, miesięcy, poziomów, przycisków i komunikaty są po angielsku

## Grill me — przegląd 2026-12-14: osobna sekcja warrozy i domyślnie zwinięte sekcje Ustawień

- **Decyzja użytkownika (AI-resolvable co do znaczenia):** „W ustawieniach wyciągnij monitorowanie warrozy jako osobną sekcję; wszystkie sekcje w ustawieniach domyślnie zwinięte”. Interpretacja: globalne Ustawienia (`Views/Settings.elm`), bo przełącznik warrozy był zagrzebany w sekcji „Pasieczyska towarowe”, a jedyną domyślnie rozwiniętą sekcją był profil publiczny (`expandedSettingsSections = [ SectionPublicProfile ]` w `Main.elm`). Checkbox per ul w karcie ula (`Views/HiveDetail.elm`, sekcja „Ustawienia” ula) pozostaje bez zmian — wymaga tego `varroa-monitoring` spec; gdyby użytkownik miał na myśli kartę ula, jest to osobna, odwracalna zmiana.
- **Zachowanie/UX:** nowa, niezależnie zwijana sekcja „Monitorowanie warrozy” bezpośrednio po „Pasieczyskach towarowych” (zależność od modułu towarowego zostaje w treści: przełącznik nieaktywny + pomoc „Najpierw włącz Pasieczyska Towarowe.”); wszystkie sekcje startują zwinięte, stan sesyjny bez persystencji jak dotychczas.
- **Model danych/Firestore/uprawnienia:** bez zmian — ten sam przełącznik `enableVarroaMonitoring`, ten sam zapis błyskawiczny w `users/{uid}`, brak nowych pól i reguł.
- **Przypadki brzegowe:** wyłączony moduł towarowy → przełącznik w nowej sekcji nieaktywny z wyjaśnieniem, zapisana wartość bez zmian; stare ustawienia bez pola → `false` jak dotychczas.
- **Offline/PWA/mobile/dark:** brak zmian poza układem nagłówków; ta sama stylistyka `settings-section-toggle`, `aria-expanded`, PL/EN (nowy tytuł sekcji w `I18n/Settings.elm`).
- **Wydajność/koszt:** brak (`Cmd.none` przy zwijaniu, brak nowych odczytów/zapisów).
- **Testy/akceptacja:** E2E w `settings.spec.js` (osobna sekcja warrozy: brak przełącznika w sekcji pasieczysk, obecny we własnej, zapis flagi; wszystkie sekcje domyślnie zwinięte) i `public-profile.spec.js` (profil domyślnie zwinięty); `make test_openspec`, `make elm_test`, `make e2e_test`.
- **Otwarte pytania:** brak blokujących. Ryzyko: testy E2E zakładające rozwinięty profil publiczny przy wejściu — zaktualizowane w tym zadaniu.
