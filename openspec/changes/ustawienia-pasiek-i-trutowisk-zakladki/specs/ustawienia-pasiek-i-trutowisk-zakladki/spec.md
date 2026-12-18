# ustawienia-pasiek-i-trutowisk-zakladki Specification

## Purpose

Dodaje pasek zakładek w widoku pasieki towarowej z nowymi zakładkami „Ustawienia” i placeholder „Zbor”, a w widoku trutowiska zakładkę „Ustawienia”. Ustawienia przenoszone są z okna edycji pasieczyska (przycisk ✏️) do zakładki „Ustawienia”; w trutowisku zakładka zastępuje także ołówek zmiany nazwy ulika weselnego. Przyciski ołówkowe są usuwane. Zakładka „Zbor” jest placeholderem bez danych i zapisu. Nie modyfikuje karty ula towarowego, ulików weselnych ani modelu danych.

## ADDED Requirements

### Requirement: Pasek zakładek widoku pasieki towarowej
Widok pasieki towarowej SHALL renderować pasek zakładek w kolejności: „Ule”, „Monitorowanie warrozy” (tylko gdy globalne monitorowanie jest włączone), „Poławianie pyłku” (tylko gdy poławianie jest włączone dla tej pasieki), „Ustawienia” oraz „Zbor”. Zakładki „Ustawienia” i „Zbor” są zawsze widoczne w widoku pasieki towarowej. Pasek SHALL zawierać wyłącznie jedną aktywną zakładkę, a pod paskiem SHALL być renderowana wyłącznie treść aktywnej zakładki.

#### Scenario: Domyślna zakładka po otwarciu pasieki
- **WHEN** użytkownik otworzy widok pasieki towarowej
- **THEN** aktywna jest zakładka „Ule”
- **AND** pasek pokazuje „Ustawienia” i „Zbor” jako nieaktywne

#### Scenario: Kolejność i warunkowa widoczność zakładek
- **GIVEN** globalne monitorowanie warrozy i poławianie pyłku są włączone dla pasieki
- **WHEN** użytkownik wyświetli pasek zakładek
- **THEN** kolejność to: „Ule”, „Monitorowanie warrozy”, „Poławianie pyłku”, „Ustawienia”, „Zbor”

#### Scenario: Ukrycie warunkowych zakładek
- **GIVEN** globalne monitorowanie warrozy lub poławianie pyłku jest wyłączone
- **WHEN** użytkownik wyświetli pasek zakładek
- **THEN** brak odpowiedniej zakładki funkcji
- **AND** „Ustawienia” i „Zbor” nadal są widoczne

#### Scenario: Dostępność i responsywność paska
- **WHEN** użytkownik porusza się klawiaturą po pasku lub otworzy widok na ekranie 375 px
- **THEN** aktywna zakładka ma poprawiony stan `aria-selected`/`aria-pressed`, pozostałe mają stan nieaktywny
- **AND** Enter lub Space aktywują skupioną zakładkę
- **AND** przyciski zawijają się bez poziomego przepełnienia i mają obszar aktywacji co najmniej 44 px

### Requirement: Zakładka „Ustawienia” w pasiece towarowej
Zakładka „Ustawienia” w widoku pasieki towarowej SHALL zawierać całą zawartość istniejącego modala edycji pasieczyska: pole nazwy, wybór metody pomiaru warrozy, przełącznik „Włącz poławianie pyłku”, warunkowe pola interwałów opróżniania poławiacza dennicowego i powałkowego, link NFC z akcjami kopiowania i zapisu tagu (gdy przeglądarka wspiera Web NFC) oraz przyciski „Anuluj” i „Zapisz”. Sekcje warrozy i poławiania są widoczne dla pasieki towarowej.

#### Scenario: Otwarcie ustawień pasieki
- **WHEN** użytkownik kliknie zakładkę „Ustawienia” pasieki towarowej
- **THEN** widzi pole nazwy wypełnione aktualną nazwą
- **AND** widzi bieżącą metodę pomiaru warrozy
- **AND** widzi przełącznik poławiania pyłku w stanie zgodnym z danymi pasieki
- **AND** widzi link NFC i przyciski Anuluj/Zapisz

#### Scenario: Zapis zmian ustawień
- **WHEN** użytkownik zmieni nazwę, metodę warrozy lub interwały i kliknie „Zapisz”
- **THEN** dane pasieki zostają zaktualizowane tymi samymi polami co dotychczasowy modal
- **AND** aplikacja używa istniejącego przepływu zapisu i reguł Firestore
- **AND** po zapisze zakładka pozostaje aktywna, a dane formularza odzwierciedlają zapisane wartości

#### Scenario: Anulowanie szkicu
- **WHEN** użytkownik zmieni pole w „Ustawieniach” i kliknie „Anuluj”
- **THEN** szkic zostaje odrzucony
- **AND** dane pasieki pozostają niezmienione
- **AND** nie następuje zapis do Firestore

#### Scenario: Przełączanie zakładek bez zapisu
- **WHEN** użytkownik ma niezapisany szkic w „Ustawieniach” i przełączy się na „Zbor” lub „Ule”
- **THEN** szkic pozostaje w pamięci sesyjnej
- **AND** nie następuje żaden zapis do Firestore
- **AND** powrót do „Ustawień” pokazuje szkic

### Requirement: Walidacja interwałów poławiania pyłku
Przełącznik „Włącz poławianie pyłku” SHALL sterować widocznością pól interwałów w szkicu. Przy włączonym poławianiu pola „Co ile dni opróżniać poławiacz dennicowy” i „Co ile dni opróżniać poławiacz powałkowy” SHALL być widoczne i wymagać całkowitej liczby całkowitej ≥ 1. Przy wyłączonym poławianiu pola interwałów SHALL nie być renderowane, a zapis SHALL zachować dotychczasowe wartości interwałów bez ich walidacji.

#### Scenario: Włączone poławianie z poprawnymi interwałami
- **WHEN** użytkownik włączy poławianie pyłku i poda poprawne interwały
- **THEN** pola są widoczne
- **AND** zapis może się powieść po kliknięciu „Zapisz”

#### Scenario: Wyłączone poławianie zachowuje interwały
- **GIVEN** pasieka ma zapisane interwały dennicowy i powałkowy
- **WHEN** użytkownik wyłączy poławianie i kliknie „Zapisz”
- **THEN** pola interwałów nie są renderowane
- **AND** zapisane wartości interwałów pozostają niezmienione

#### Scenario: Nieprawidłowy interwał
- **WHEN** użytkownik włączy poławianie i poda niepoprawną wartość interwału (np. pustą, ujemną lub niecałkowitą)
- **THEN** widoczny jest błąd walidacji
- **AND** zapis nie następuje

### Requirement: Zakładka-placeholder „Zbor” w pasiece towarowej
Zakładka „Zbor” w widoku pasieki towarowej SHALL renderować wyłącznie przetłumaczony komunikat, że funkcja jest w przygotowaniu. Zakładka SHALL NOT zawierać formularza, listy danych, wywołań zapisu ani ładowania nowych danych. Jej widoczność i zawartość SHALL być niezależne od przełącznika „Włącz poławianie pyłku” i od flagi monitorowania warrozy.

#### Scenario: Otwarcie placeholdera
- **WHEN** użytkownik kliknie zakładkę „Zbor”
- **THEN** widzi komunikat, że funkcja jest w przygotowaniu
- **AND** nie widzi formularza ani przycisku zapisu

#### Scenario: Placeholder nie zapisuje danych
- **WHEN** użytkownik otworzy „Zbor” i spróbuje jakiegokolwiek działania dostępnego w tej zakładce
- **THEN** nie następuje żaden zapis do Firestore ani zmiana danych pasieki

#### Scenario: Placeholder niezależny od funkcji
- **GIVEN** poławianie pyłku jest wyłączone dla pasieki
- **WHEN** użytkownik otworzy „Zbor”
- **THEN** placeholder nadal jest widoczny i działa tak samo jak przy włączonym poławianiu

### Requirement: Pasek zakładek widoku trutowiska
Widok trutowiska SHALL renderować pasek zakładek w kolejności: „Ule” oraz „Ustawienia”. Zakładka „Ule” SHALL pozostać domyślną i zawierać dotychczasową listę ulików z filtrem stanu oraz przełącznikiem „Tylko wymagające akcji”. Zakładka „Ustawienia” SHALL być zawsze widoczna. Widok trutowiska SHALL NOT zawierać zakładki „Zbor”.

#### Scenario: Domyślna zakładka trutowiska
- **WHEN** użytkownik otworzy widok trutowiska
- **THEN** aktywna jest zakładka „Ule”
- **AND** widzi listę ulików z istniejącymi filtrami i akcjami
- **AND** pasek zawiera „Ustawienia”

#### Scenario: Brak zakładki Zbor
- **WHEN** użytkownik wyświetli pasek zakładek trutowiska
- **THEN** nie ma zakładki „Zbor”
- **AND** są tylko „Ule” i „Ustawienia”

#### Scenario: Dostępność paska trutowiska
- **WHEN** użytkownik użyje klawiatury lub wąskiego ekranu
- **THEN** zakładki są dostępne, mają poprawiony stan `aria-selected`/`aria-pressed` i zawijają się bez poziomego przepełnienia
- **AND** cele dotykowe są co najmniej 44 px

### Requirement: Zakładka „Ustawienia” w trutowisku
Zakładka „Ustawienia” w widoku trutowiska SHALL zawierać nazwę trutowiska, link NFC z akcjami kopiowania i zapisu tagu (gdy wspierane) oraz listę ulików trutowiska z akcją zmiany nazwy. Sekcje warrozy i poławiania pyłku SHALL NOT być renderowane, ponieważ dotyczą pasiek towarowych. Zmiana nazwy ulika używa istniejącego przepływu i dialogu; zapis nazwy trutowiska używa istniejącego przepływu aktualizacji pasieczyska.

#### Scenario: Otwarcie ustawień trutowiska
- **WHEN** użytkownik kliknie zakładkę „Ustawienia” trutowiska
- **THEN** widzi nazwę trutowiska wypełnioną aktualną nazwą
- **AND** widzi link NFC i przyciski Anuluj/Zapisz
- **AND** widzi listę ulików z ich nazwami i akcją zmiany nazwy
- **AND** nie widzi sekcji warrozy ani poławiania pyłku

#### Scenario: Zapis nazwy trutowiska
- **WHEN** użytkownik zmieni nazwę trutowiska i kliknie „Zapisz”
- **THEN** nazwa trutowiska zostaje zaktualizowana istniejącym przepływem
- **AND** nie następuje zmiana ulików ani innych pól

#### Scenario: Zmiana nazwy ulika z ustawień
- **WHEN** użytkownik w zakładce „Ustawienia” aktywuje „Zmień nazwę” przy uliku i potwierdzi nową nazwę
- **THEN** ulik otrzymuje nową nazwę istniejącym procesem zmiany nazwy
- **AND** karta ulika w zakładce „Ule” pokazuje zaktualizowaną nazwę po odświeżeniu/danych

#### Scenario: Pusta lista ulików
- **GIVEN** trutowisko nie ma ulików
- **WHEN** użytkownik otworzy „Ustawienia”
- **THEN** widzi nazwę/NFC i komunikat, że nie ma ulików w tym trutowisku
- **AND** nie widzi błędu ani pustej interaktywnej listy

#### Scenario: Anulowanie szkicu ustawień trutowiska
- **WHEN** użytkownik zmieni nazwę trutowiska i kliknie „Anuluj”
- **THEN** szkic zostaje odrzucony
- **AND** nazwa trutowiska oraz uliki pozostają niezmienione
- **AND** nie następuje zapis do Firestore

### Requirement: Usunięcie przycisków ołówkowych
W widoku listy pasieczysk SHALL NOT być renderowany przycisk ✏️ edycji pasieczyska. W widoku trutowiska, na karcie ulika, SHALL NOT być renderowany przycisk ✏️ zmiany nazwy ulika. Funkcja edycji pasieczyska jest osiągalna z zakładki „Ustawienia” widoku pasieki towarowej, a funkcja zmiany nazwy ulika — z zakładki „Ustawienia” widoku trutowiska. Przyciski usuwania, przeciągania, przestawiania, dodawania oraz alerty pozostają nietknięte.

#### Scenario: Brak ołówka edycji pasieczyska
- **WHEN** użytkownik wyświetli listę pasieczysk
- **THEN** na karcie pasieczyska nie ma przycisku ✏️
- **AND** przycisk usuwania oraz pozostałe akcje są nadal widoczne

#### Scenario: Brak ołówka zmiany nazwy ulika
- **WHEN** użytkownik wyświetli kartę ulika w trutowisku
- **THEN** na karcie nie ma przycisku ✏️
- **AND** przyciski 🚚 i 🗑️ oraz alert `(!)` pozostają widoczne

#### Scenario: Dostęp do funkcji po usunięciu ołówka
- **WHEN** użytkownik chce edytować pasieczysko lub zmienić nazwę ulika
- **THEN** może to zrobić przez zakładkę „Ustawienia” odpowiedniego widoku
- **AND** istniejące działania zapisu i walidacji działają jak dotychczas

### Requirement: Stan sesyjny zakładek i brak trwałego zapisu
Aktywna zakładka w widoku pasieki towarowej i widoku trutowiska SHALL być wyłącznie stanem sesyjnym w `Model`. Przełączenie zakładki SHALL NOT zapisywać danych w Firestore ani `localStorage`. Otwarcie lub ponowne otwarcie widoku SHALL resetować aktywną zakładkę do „Ule” („Ustawienia” w trutowisku nie jest domyślna). Szkic formularza ustawień SHALL być stanem sesyjnym; bez „Zapisz” nie następuje żaden zapis, a „Anuluj” odrzuca szkic.

#### Scenario: Przełączenie bez zapisu
- **WHEN** użytkownik przełącza zakładki „Ule”, „Ustawienia” i „Zbor” w pasiece towarowej
- **THEN** aplikacja nie zapisuje wyboru zakładki ani szkicu w Firestore ani `localStorage`

#### Scenario: Reset po ponownym otwarciu
- **GIVEN** użytkownik zostawił widok pasieki towarowej z aktywną zakładką „Ustawienia”
- **WHEN** wróci do listy pasieczysk i otworzy tę samą pasiekę ponownie
- **THEN** aktywna jest zakładka „Ule”
- **AND** szkic ustawień nie jest restaurowany

#### Scenario: Reset trutowiska
- **GIVEN** użytkownik zostawił widok trutowiska z aktywną zakładką „Ustawienia”
- **WHEN** wróci do listy trutowisk i otworzy to samo trutowisko ponownie
- **THEN** aktywna jest zakładka „Ule”

### Requirement: Dostępność paska zakładek
Pasek zakładek SHALL być dostępny z klawiatury, SHALL mieć widoczny fokus, `aria-selected`/`aria-pressed` zgodny ze stanem aktywnej zakładki oraz obszar aktywacji co najmniej 44 px. Na wąskim ekranie pasek SHALL zawijać się bez poziomego przepełnienia.

#### Scenario: Obsługa klawiatury i aria
- **WHEN** użytkownik porusza się klawiaturą po pasku zakładek
- **THEN** aktywna zakładka ma `aria-selected="true"` lub `aria-pressed="true"`, a pozostałe mają stan nieaktywny
- **AND** Enter lub Space aktywują skupioną zakładkę przy widocznym fokusie

#### Scenario: Wąski ekran
- **WHEN** użytkownik otworzy widok na ekranie 375 px
- **THEN** przyciski zakładek zawijają się w kilka wierszy bez wyjścia poza ekran
- **AND** każdy przycisk ma obszar aktywacji co najmniej 44 px

### Requirement: Języki i responsywność formularza oraz placeholdera
Etykiety nowych zakładek, pól, przycisków i komunikatu placeholdera SHALL być przetłumaczone na PL i EN. Formularz ustawień SHALL używać istniejących etykiet powiązanych z polami, komunikatów błędów dostępnych dla czytników ekranu oraz stylów `dark:` i responsywnych bez nowych sztywnych szerokości. Komunikat placeholdera SHALL być przetłumaczony w obu językach.

#### Scenario: Angielskie etykiety
- **WHEN** użytkownik zmieni interfejs na angielski i otworzy pasiekę towarową lub trutowisko
- **THEN** zakładki mają etykiety angielskie (w tym „Settings” i „Harvest” dla „Zbor” w pasiece towarowej)
- **AND** pola oraz komunikaty placeholdera są przetłumaczone

#### Scenario: Wąski ekran i tryb ciemny
- **WHEN** użytkownik otworzy dowolny z tych widoków na ekranie 375 px w trybie ciemnym
- **THEN** pasek zakładek zawija się bez wyjścia poza ekran
- **AND** formularz ustawień i komunikat placeholdera mają czytelny kontrast oraz widoczny fokus

### Requirement: Testy akceptacyjne
Zmiany SHALL mieć testy Elm i E2E potwierdzające: kolejność i warunkową widoczność zakładek, domyślną zakładkę „Ule”, reset przy ponownym otwarciu, zapis i anulowanie ustawień, zachowanie interwałów przy wyłączonym/włączonym poławianiu, placeholder „Zbor” bez zapisu, brak zakładki „Zbor” w trutowisku, zawartość ustawień trutowiska, zmianę nazwy ulika z ustawień oraz brak przycisków ✏️ w obu widokach.

#### Scenario: Testy zakładek i zapisu
- **WHEN** uruchomione są testy Elm i E2E widoków pasiek i trutowisk
- **THEN** testy potwierdzają wymagania powyżej, w tym że przełączanie zakładek i placeholder nie generują zapisów
- **AND** testy potwierdzają brak przycisków ✏️ na listach pasieczysk i ulików w trutowisku