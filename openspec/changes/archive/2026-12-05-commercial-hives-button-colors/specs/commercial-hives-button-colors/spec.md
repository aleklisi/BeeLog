# Spec: Kolory przycisków w widoku pasieczysk i uli towarowych

## Purpose

Ujednolica role kolorystyczne i stany interakcji przycisków w widokach pasieczysk, uli towarowych i powiązanych szczegółach, aby akcje pozostały rozpoznawalne i dostępne w jasnym oraz ciemnym motywie.

## ADDED Requirements

### Requirement: Wykorzystanie istniejących ról zamiast nowej palety
Widoki pasieczysk i uli towarowych SHALL stosować istniejące semantyczne role przycisków BeeLog (`Primary`, `Save`, `Secondary`, `Neutral`, `Destructive`, `Nfc`, `Voice`). Przyciski zmiany stanów ulików weselnych SHALL zachować istniejącą rolę `MatingState`, aby ich kolory odpowiadały osi czasu. Zmiana SHALL NOT wprowadzać nowych ról kolorystycznych ani nowych klas kolorów.

#### Scenario: Brak nowych kolorów semantycznych
- **WHEN** użytkownik przegląda akcje w widokach pasieczysk i uli towarowych
- **THEN** każda zwykła akcja korzysta z jednej z istniejących ról semantycznych, a kontrolki zmiany stanu uliku używają istniejącej roli `MatingState`
- **AND** żadna akcja nie używa lokalnego, jednorazowego koloru spoza systemu ról

#### Scenario: Kolory akcji zmiany stanu uliku weselnego
- **WHEN** użytkownik wyświetla kontrolki zmieniające stan uliku weselnego
- **THEN** kontrolki zachowują role `MatingState` i kolory zgodne z osią czasu
- **AND** pozostałe akcje w szczegółach uliku używają wspólnych ról określonych ich przeznaczeniem

#### Scenario: Spójność z istniejącymi specyfikacjami
- **WHEN** porównane zostaną role akcji z `apiary-views`, `hives`, `nfc-and-data`, `ui-theme-colors` i `commercial-hive-ordering`
- **THEN** kolory i zachowania w widokach towarowych są z nimi zgodne

### Requirement: Ciemnozielone akcje główne i nawigacyjne
Akcje tworzenia pasieczyska lub ula, zmiany nazwy, zapisu zmian oraz powrotu/nawigacji SHALL używać ciemnozielonej roli głównej z czytelnym tekstem i widocznymi stanami `hover` oraz `focus` w trybie jasnym i ciemnym (`dark:`).

#### Scenario: Tworzenie i zmiana nazwy
- **WHEN** użytkownik widzi akcję dodania pasieczyska, dodania ula lub zmiany nazwy
- **THEN** akcja jest ciemnozielona i wizualnie wyróżniona jako główna

#### Scenario: Zapis zmian
- **WHEN** użytkownik widzi akcję zapisu zmian w widoku ula
- **THEN** akcja jest ciemnozielona, ma czytelny tekst i widoczny stan fokusu

#### Scenario: Powrót i nawigacja
- **WHEN** użytkownik widzi akcję powrotu do listy pasieczysk, listy uli lub innego widoku
- **THEN** akcja jest ciemnozielona i odróżnialna od akcji destrukcyjnych

#### Scenario: Widok w trybie ciemnym
- **WHEN** użytkownik korzysta z trybu ciemnego
- **THEN** ciemnozielone akcje zachowują czytelny kontrast tekstu i tła oraz widoczny stan fokusu

### Requirement: Czerwone akcje destrukcyjne
Akcje usunięcia ula, pasieczyska lub korpusu SHALL używać czerwonej roli destrukcyjnej z czytelnym tekstem, etykietą dostępności i widocznymi stanami `hover` oraz `focus` w obu motywach.

#### Scenario: Usunięcie ula lub pasieczyska
- **WHEN** użytkownik widzi akcję usunięcia ula albo pasieczyska
- **THEN** akcja jest czerwona i odróżnialna od akcji głównej oraz anulowania

#### Scenario: Usunięcie korpusu
- **WHEN** użytkownik widzi akcję usunięcia korpusu
- **THEN** akcja jest czerwona, a przy minimalnej liczbie korpusów pozostaje nieaktywna z wyjaśnieniem

#### Scenario: Potwierdzenie usunięcia
- **WHEN** użytkownik otworzy potwierdzenie usunięcia
- **THEN** przycisk potwierdzający usunięcie jest czerwony, a przycisk anulowania jest neutralny

#### Scenario: Rozpoznawalność poza kolorem
- **WHEN** użytkownik przegląda akcję usunięcia
- **THEN** jej rola jest czytelna również z etykiety, ikony lub położenia, a nie wyłącznie z koloru

### Requirement: Anulowanie jako akcja drugorzędna, nie czerwona
Akcje anulowania zmian oraz anulowania potwierdzenia usunięcia SHALL używać roli drugorzędnej lub neutralnej. Anulowanie SHALL NOT używać czerwonej roli destrukcyjnej.

#### Scenario: Anulowanie edycji
- **WHEN** użytkownik widzi akcję anulowania zmian w widoku ula lub pasieczyska
- **THEN** akcja ma neutralny/drugorzędny wygląd i nie jest czerwona

#### Scenario: Anulowanie potwierdzenia usunięcia
- **WHEN** użytkownik otworzy potwierdzenie usunięcia i wybierze anulowanie
- **THEN** akcja anulowania jest neutralna, a usunięcie nie następuje

#### Scenario: Odróżnienie anulowania od usunięcia
- **WHEN** obok siebie widoczne są akcje anulowania i usunięcia
- **THEN** są wizualnie różne, a użytkownik nie może pomylić anulowania z destrukcyjnym usunięciem

#### Scenario: Czytelna etykieta anulowania
- **WHEN** akcja anulowania jest wyświetlana jako kompaktowa
- **THEN** ma czytelną etykietę lub dostępną nazwę dla czytników ekranu

### Requirement: Niebieskie akcje NFC i brązowe dyktowanie
Akcje kopiowania, przypisywania lub odczytu linku/tagu NFC SHALL używać niebieskiej roli NFC, a akcje rozpoczęcia i zatrzymania dyktowania notatek SHALL używać brązowej roli Voice, z czytelnym kontrastem w obu motywach.

#### Scenario: Akcja NFC w widoku ula
- **WHEN** użytkownik widzi akcję kopiowania lub przypisania linku NFC
- **THEN** akcja jest niebieska i odróżnialna od akcji głównej oraz destrukcyjnej

#### Scenario: Dyktowanie notatki
- **WHEN** użytkownik widzi akcję rozpoczęcia lub zatrzymania dyktowania notatki
- **THEN** akcja jest brązowa i pozostaje czytelna także w stanie nagrywania

#### Scenario: Tryb ciemny dla NFC i dyktowania
- **WHEN** użytkownik korzysta z trybu ciemnego
- **THEN** akcje NFC i dyktowania zachowują czytelny kontrast i widoczny stan fokusu

### Requirement: Neutralny uchwyt zmiany kolejności
Kafelki uli i korpusy przeznaczone do przeciągania SHALL mieć neutralną powierzchnię, widoczny uchwyt lub ikonę przeciągania oraz wyraźny pierścień fokusu. Możliwość przeciągania SHALL NOT być sygnalizowana wyłącznie kolorem.

#### Scenario: Widoczny uchwyt przeciągania
- **WHEN** użytkownik widzi kafelek ula lub korpus, który można przeciągnąć
- **THEN** widzi uchwyt `⠿` lub równoważną ikonę oraz kursor `grab`

#### Scenario: Przeciągany element
- **WHEN** użytkownik rozpocznie przeciąganie
- **THEN** kursor zmienia się na `grabbing`, a przeciągany element otrzymuje wyraźne wyróżnienie

#### Scenario: Fokus na uchwycie
- **WHEN** użytkownik przeniesie fokus klawiaturą na uchwyt przeciągania
- **THEN** widoczny jest pierścień fokusu, a uchwyt ma dostępną etykietę opisującą zmianę kolejności

#### Scenario: Uchwyt w trybie ciemnym
- **WHEN** użytkownik korzysta z trybu ciemnego
- **THEN** uchwyt i powierzchnia kafelka pozostają czytelne i odróżnialne od tła

### Requirement: Stany nieaktywne i ładowania
Przyciski nieaktywne oraz przyciski w stanie ładowania SHALL pozostać czytelne, SHALL mieć obniżoną intensywność bez utraty kontrastu tekstu i SHALL informować o stanie przez `disabled` lub `aria-disabled`.

#### Scenario: Przycisk nieaktywny
- **WHEN** akcja jest niedostępna (np. usunięcie ostatniego korpusu)
- **THEN** przycisk ma `disabled`, czytelną etykietę i wyjaśnienie w podpowiedzi
- **AND** nie wygląda jak aktywna akcja

#### Scenario: Przycisk w stanie ładowania
- **WHEN** akcja jest w trakcie wykonywania
- **THEN** przycisk ma `aria-disabled="true"`, blokuje ponowne kliknięcie i pokazuje czytelny stan ładowania

#### Scenario: Czytelność stanu nieaktywnego w trybie ciemnym
- **WHEN** użytkownik korzysta z trybu ciemnego, a przycisk jest nieaktywny
- **THEN** tekst i obramowanie pozostają wystarczająco czytelne, aby zrozumieć etykietę

### Requirement: Widoczny fokus klawiatury i spójność między widokami
Wszystkie akcje SHALL mieć widoczny stan `focus-visible` w obu motywach. Te same role SHALL wyglądać tak samo na liście pasieczysk, liście uli, w szczegółach ula i w szczegółach ulika.

#### Scenario: Fokus klawiatury na akcji
- **WHEN** użytkownik przeniesie fokus klawiaturą na dowolną akcję
- **THEN** widoczny pierścień lub obramowanie odróżnia akcję od otoczenia

#### Scenario: Spójność listy i szczegółów
- **WHEN** użytkownik porówna tę samą rolę akcji na liście i w szczegółach
- **THEN** akcja ma ten sam kolor, rozmiar i sposób zachowania fokusu

#### Scenario: Spójność ula i ulika
- **WHEN** użytkownik porówna akcje w widoku ula towarowego i ulika weselnego
- **THEN** role główne, destrukcyjne, anulowania, NFC i dyktowania wyglądają spójnie

### Requirement: Testy ról i stanów akcji
Zmiana SHALL być pokryta testami weryfikującymi mapowanie ról, brak czerwonego anulowania, widoczność fokusu oraz stany nieaktywne i przeciąganie.

#### Scenario: Test mapowania ról
- **WHEN** uruchomione są testy komponentów lub widoków
- **THEN** potwierdzają, że akcje główne, destrukcyjne, anulowania, NFC i dyktowania korzystają z właściwych ról

#### Scenario: Test anulowania
- **WHEN** uruchomiony jest test anulowania
- **THEN** potwierdza, że anulowanie nie ma czerwonej roli i nie usuwa danych

#### Scenario: Test E2E przeciągania
- **WHEN** uruchomiony jest test E2E zmiany kolejności
- **THEN** test potwierdza widoczny uchwyt, stan przeciągania i brak otwarcia szczegółów po upuszczeniu

#### Scenario: Test E2E stanów nieaktywnych
- **WHEN** uruchomiony jest test E2E akcji nieaktywnej lub ładowania
- **THEN** test potwierdza `disabled`/`aria-disabled`, czytelność etykiety i brak ponownego wykonania akcji
