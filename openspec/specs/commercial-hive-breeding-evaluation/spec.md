# commercial-hive-breeding-evaluation Specification

## Purpose

Ocena hodowlana pozwala pszczelarzowi towarowemu zapisywać ustrukturyzowane przeglądy hodowlane wybranych uli (23 pytania, zapis jako zwykła notatka bez tagów) i eksportować je do CSV per ul oraz zbiorczo dla wszystkich oznaczonych uli towarowych.

## Requirements

### Requirement: Globalny przełącznik oceny hodowlanej
Ustawienia użytkownika SHALL przechowywać flagę `enableBreedingEvaluation` (boolean), domyślnie `false` dla nowego użytkownika i dla istniejących ustawień bez tego pola. Przełącznik **„Włącz ule w ocenie hodowlanej”** SHALL znajdować się w sekcji **Pasieczyska towarowe** bezpośrednio pod **„Włącz Pasieczyska Towarowe”**, SHALL być aktywny tylko przy włączonym module towarowym i SHALL zapisywać się w `users/{uid}`.

#### Scenario: Nowy użytkownik ma ocenę wyłączoną
- **WHEN** nowy użytkownik otworzy Ustawienia i sekcję Pasieczyska towarowe
- **THEN** przełącznik „Włącz ule w ocenie hodowlanej” jest odznaczony
- **AND** flaga `enableBreedingEvaluation` ma wartość `false`

#### Scenario: Stare ustawienia bez pola oceny
- **WHEN** aplikacja wczytuje ustawienia użytkownika, które nie zawierają pola `enableBreedingEvaluation`
- **THEN** aplikacja przyjmuje `false` i nie zmienia pozostałych ustawień
- **AND** użytkownik nie widzi checkboxa „Ul w ocenie” w szczegółach ula

#### Scenario: Włączenie oceny jest trwałe
- **WHEN** użytkownik zaznaczy „Włącz ule w ocenie hodowlanej” i ponownie się zaloguje
- **THEN** przełącznik pozostaje zaznaczony
- **AND** flaga `enableBreedingEvaluation` ma wartość `true`

#### Scenario: Moduł towarowy wyłączony
- **WHEN** użytkownik wyłączy „Włącz Pasieczyska Towarowe”
- **THEN** przełącznik oceny hodowlanej jest nieaktywny i pokazuje wyjaśnienie
- **AND** zapisana wartość `enableBreedingEvaluation` pozostaje bez zmian

#### Scenario: Wyłączenie oceny nie usuwa danych
- **WHEN** użytkownik wyłączy globalny przełącznik oceny, mimo że istnieją ule z flagą „Ul w ocenie” i notatki z przeglądami
- **THEN** checkbox „Ul w ocenie” oraz sekcja „Przegląd do oceny” są ukryte
- **AND** flagi uli i notatki pozostają w Firestore
- **AND** ponowne włączenie oceny przywraca widoczność dla uli z zapisaną flagą

---

### Requirement: Flaga „Ul w ocenie”
Ul towarowy SHALL przechowywać `breedingEvaluationEnabled` (boolean, domyślnie `false`). Przy włączonej ocenie globalnej sekcja **„Ustawienia”** SHALL zawierać checkbox **„Ul w ocenie”**, który zapisuje zmianę natychmiast. Zaznaczenie SHALL pokazywać drugą zwijaną sekcję **„Przegląd do oceny”** pod ustawieniami; odznaczenie SHALL ją ukrywać. Uliki weselne SHALL NOT mieć tej flagi ani sekcji.

#### Scenario: Domyślnie ul nie jest w ocenie
- **WHEN** użytkownik otworzy szczegóły ula towarowego po raz pierwszy
- **THEN** checkbox „Ul w ocenie” jest odznaczony
- **AND** pole `breedingEvaluationEnabled` ma wartość `false`
- **AND** sekcja „Przegląd do oceny” nie jest widoczna

#### Scenario: Zaznaczenie ula do oceny
- **WHEN** użytkownik zaznaczy „Ul w ocenie”
- **THEN** pole `breedingEvaluationEnabled` zostaje zapisane jako `true`
- **AND** pod sekcją „Ustawienia” pojawia się zwijana sekcja „Przegląd do oceny”
- **AND** sekcja jest domyślnie zwinięta

#### Scenario: Sekcja oceny przy zwiniętych ustawieniach
- **WHEN** ul ma zaznaczone „Ul w ocenie”, a użytkownik zwinie sekcję „Ustawienia”
- **THEN** sekcja „Przegląd do oceny” nadal jest widoczna pod sekcją „Ustawienia”
- **AND** nie jest duplikowana wewnątrz zwijanej treści ustawień

#### Scenario: Odznaczenie ula
- **WHEN** użytkownik odznaczy „Ul w ocenie”
- **THEN** pole `breedingEvaluationEnabled` zostaje zapisane jako `false`
- **AND** sekcja „Przegląd do oceny” znika
- **AND** istniejące notatki z przeglądami pozostają w sekcji „Notatki”

#### Scenario: Uliki weselne bez oceny
- **WHEN** użytkownik otworzy szczegóły ulika weselnego
- **THEN** widok nie zawiera checkboxa „Ul w ocenie” ani sekcji „Przegląd do oceny”

---

### Requirement: Zwijana sekcja „Przegląd do oceny”
Sekcja **„Przegląd do oceny”** SHALL być niezależnym zwijanym komponentem pod sekcją „Ustawienia”. Nagłówek SHALL być przyciskiem z `aria-expanded` i `aria-controls`, SHALL obsługiwać Enter i Space, SHALL mieć obszar aktywacji co najmniej 44 px i SHALL używać stylistyki Ustawień w trybie jasnym i ciemnym. Stan rozwinięcia SHALL być sesyjny i SHALL resetować się przy zmianie ula.

#### Scenario: Domyślnie zwinięta
- **WHEN** użytkownik po raz pierwszy otworzy sekcję oceny dla ula z zaznaczoną flagą
- **THEN** sekcja jest zwinięta, a jej nagłówek ma `aria-expanded="false"`

#### Scenario: Rozwijanie i zwijanie
- **WHEN** użytkownik aktywuje nagłówek „Przegląd do oceny”
- **THEN** formularz oceny staje się widoczny, a nagłówek ma `aria-expanded="true"`
- **AND** ponowna aktywacja ukrywa formularz, nie wywołując zapisu do Firestore

#### Scenario: Brak trwałego zapisu stanu
- **WHEN** użytkownik zmieni stan rozwinięcia sekcji oceny
- **THEN** aplikacja nie zapisuje tego stanu w ustawieniach użytkownika ani w pamięci trwałej przeglądarki

#### Scenario: Reset przy zmianie ula
- **WHEN** użytkownik przejdzie do szczegółów innego ula towarowego
- **THEN** sekcja „Przegląd do oceny” jest zwinięta

#### Scenario: Obsługa klawiatury i trybu ciemnego
- **WHEN** użytkownik użyje klawiatury lub trybu ciemnego
- **THEN** nagłówek, chevron i formularz mają czytelny kontrast oraz widoczny stan fokusu

---

### Requirement: Katalog pytań formularza
Formularz SHALL zawierać 5 sekcji i 23 pytania w kolejności określonej w katalogu pytań poniżej oraz metadane: datę przeglądu, ocenę ogólną 1–10, rekomendację i dodatkowe uwagi. Wszystkie etykiety i opcje SHALL być dostępne w języku polskim i angielskim. Odpowiedzi poza datą SHALL być opcjonalne, z opcją braku odpowiedzi „—”; pytania ze skalą SHALL ofreować wyłącznie wartości od 1 do 10.

#### Scenario: Wszystkie sekcje i pytania są widoczne
- **WHEN** użytkownik rozwinie sekcję „Przegląd do oceny”
- **THEN** widzi 5 sekcji i wszystkie 23 pytania w kolejności z katalogu
- **AND** widzi pola daty przeglądu, oceny ogólnej, rekomendacji i dodatkowych uwag

#### Scenario: Skale i opisy krańców
- **WHEN** użytkownik wyświetla pytanie ze skalą 1–10
- **THEN** może wybrać wartość od 1 do 10
- **AND** widzi opis obu krańców skali w aktualnym języku

#### Scenario: Pytania wieloczęściowe
- **WHEN** użytkownik wypełnia Q9, Q16, Q19 lub Q21
- **THEN** widzi osobne pola dla każdej części pytania
- **AND** może wypełnić tylko wybrane części, a brakujące części są zapisywane jako „—”

#### Scenario: Lista pożytków Q17
- **WHEN** użytkownik dodaje wiersz miodu z pożytków
- **THEN** podaje nazwę pożytku i masę w kilogramach
- **AND** może dodać kolejny wiersz lub usunąć istniejący
- **AND** łączna masa jest obliczana automatycznie z niepustych wierszy

#### Scenario: Wykluczające się objawy chorób
- **WHEN** użytkownik zaznaczy „Brak” w Q20
- **THEN** pozostałe opcje chorób są odznaczone lub nieaktywne
- **AND** zaznaczenie choroby powoduje odznaczenie „Brak”

#### Scenario: Walidacja liczb
- **WHEN** użytkownik wpisze wartość ujemną lub Q22 spoza zakresu 0–100
- **THEN** formularz pokazuje błąd przy polu i nie pozwala zapisać przeglądu

#### Scenario: Para wynik i metoda Varroa
- **WHEN** użytkownik poda wynik Q21a bez metody Q21b albo metodę bez wyniku
- **THEN** formularz pokazuje błąd i nie pozwala zapisać przeglądu

**Katalog pytań**

| ID | Sekcja | Pytanie | Typ odpowiedzi |
| --- | --- | --- | --- |
| Q1 | Czerwienie i dynamika rozwoju rodziny | Ile ramek czerwiu krytego znajduje się w gnieździe? (Wskazuje na dynamikę rozwoju z ostatnich 2–3 tygodni). | liczba całkowita ≥ 0 |
| Q2 | Czerwienie i dynamika rozwoju rodziny | Ile ramek czerwiu otwartego (jajeczek i larw) jest w gnieździe? (Pokazuje aktualną intensywność czerwienia matki). | liczba całkowita ≥ 0 |
| Q3 | Czerwienie i dynamika rozwoju rodziny | Jaka jest zwartość czerwiu (tzw. czerw zwarty vs. rozstrzelony)? (Ocena w skali np. 1–10; puste komórki mogą świadczyć o chowie wsobnym, chorobie lub wadzie matki). | skala 1–10 |
| Q4 | Czerwienie i dynamika rozwoju rodziny | Czy na jednej ramce znajduje się czerw w różnym wieku, czy plastry są zaczerwione „od dechy do dechy”? (Świadczy o tempie i systematyczności składania jaj). | wybór jednej opcji |
| Q5 | Czerwienie i dynamika rozwoju rodziny | Ile łącznie ramek obsiadają pszczoły na czarno? (Ocena ogólnej siły rodziny). | liczba całkowita ≥ 0 |
| Q6 | Czerwienie i dynamika rozwoju rodziny | Jak dynamiczny jest rozwój wiosenny rodziny w porównaniu do średniej w pasiece? (Wczesny start vs. powolne dochodzenie do siły). | skala 1–10 |
| Q7 | Nastrój rojowy i skłonność do cichej wymiany | Czy w rodzinie występuje nastrój rojowy? | Tak / Nie / — |
| Q8 | Nastrój rojowy i skłonność do cichej wymiany | Czy pszczoły budują miseczki matecznikowe? Jeśli tak – czy są puste, czy podlane mleczkiem/zaczerwione? | wybór jednej opcji |
| Q9a | Nastrój rojowy i skłonność do cichej wymiany | Ile mateczników rojowych założono – otwarte? | liczba całkowita ≥ 0 |
| Q9b | Nastrój rojowy i skłonność do cichej wymiany | Ile mateczników rojowych założono – zasklepione? | liczba całkowita ≥ 0 |
| Q10 | Nastrój rojowy i skłonność do cichej wymiany | Czy rodzina reaguje na zabiegi przeciwrojowe (poszerzanie gniazda, podawanie węzy), czy nadal wchodzi w nastrój rojowy? (Cecha silnie dziedziczna). | wybór jednej opcji |
| Q11 | Nastrój rojowy i skłonność do cichej wymiany | Czy widoczne są oznaki cichej wymiany matki? (1–3 mateczniki na środku plastra przy obecnej starej matce). | wybór jednej opcji |
| Q12 | Łagodność i zachowanie na plastrach | Jak pszczoły reagują na otwarcie ula i wyjmowanie ramek? (Ocena w skali 1–10: od całkowitego spokoju po silną agresję i żądlenie). | skala 1–10 |
| Q13 | Łagodność i zachowanie na plastrach | Czy pszczoły spokojnie trzymają się plastra podczas przeglądu, czy biegają nerwowo i spływają z ramki („płyną”)? | skala 1–10 |
| Q14 | Łagodność i zachowanie na plastrach | Czy łatwo jest odnaleźć matkę na plastrze? (Matki spokojne nie uciekają w popłochu na ciemne krawędzie lub ściany ula). | wybór jednej opcji |
| Q15 | Łagodność i zachowanie na plastrach | Czy pszczoły atakują przy pracach w pobliżu wylotka (bez otwierania ula)? | Tak / Nie / — |
| Q16a | Miodność i gospodarka zapasami | Ile korpusów miodni pszczoły aktualnie zajmują i zalewają nakropem? | liczba całkowita ≥ 0 |
| Q16b | Miodność i gospodarka zapasami | Ile nadstawek pszczoły aktualnie zajmują i zalewają nakropem? | liczba całkowita ≥ 0 |
| Q17 | Miodność i gospodarka zapasami | Jaka jest masa odwirowanego miodu z poszczególnych pożytków (w kg) oraz łączny zbiór z całego sezonu? | lista wierszy: pożytek + masa ≥ 0; suma obliczana automatycznie |
| Q18 | Miodność i gospodarka zapasami | Gdzie pszczoły składają miód i pierzgę? (Czy przenoszą zapasy do nadstawek, czy „zalewają gniazdo”, ograniczając matkę w czerwieniu?). | wybór jednej opcji |
| Q19a | Miodność i gospodarka zapasami | Ile ramek rodzina odbudowała w sezonie? | liczba całkowita ≥ 0 |
| Q19b | Miodność i gospodarka zapasami | Jak szybko rodzina odbudowuje węzę? | skala 1–10 |
| Q20 | Higieniczność i zdrowotność (odporność) | Czy w rodzinie występują objawy chorób czerwiu (grzybica wapienna, zgnilec, woreczkowy) lub dorosłych pszczół (nosemoza)? | wielokrotny wybór |
| Q21a | Higieniczność i zdrowotność (odporność) | Jaki jest poziom porażenia roztoczem Varroa destructor? (wynik pomiaru) | liczba ≥ 0 |
| Q21b | Higieniczność i zdrowotność (odporność) | Jaka jest metoda pomiaru poziomu Varroa? | wybór jednej opcji |
| Q22 | Higieniczność i zdrowotność (odporność) | Jak szybko rodzina usuwa martwy lub uszkodzony czerw (test higieniczności – np. test igłowy)? (Odsetek oczyszczonych komórek po 24 godzinach). | liczba 0–100 |
| Q23 | Higieniczność i zdrowotność (odporność) | Czy pszczoły silnie kitują (propolisują) ramki i beleczki? (Utrudnia pracę, choć bywa korelowane z lepszą odpornością). | skala 1–10 |

Opcje wyboru:
- Q4: „Czerw w różnym wieku na jednej ramce”, „Plastry zaczerwione od dechy do dechy”, „Mieszany / trudno ocenić”, „—”;
- Q8: „Brak miseczek”, „Puste miseczki”, „Miseczki z mleczkiem”, „Miseczki z czerwiem”, „—”;
- Q10: „Tak, nastrój ustąpił”, „Częściowo”, „Nie, nadal nastrój rojowy”, „Nie stosowano zabiegów”, „—”;
- Q11: „Brak”, „1–3 mateczniki na środku plastra”, „Więcej niż 3 mateczniki”, „Trudno ocenić”, „—”;
- Q14: „Tak, łatwo”, „Trudno”, „Nie znaleziono matki”, „—”;
- Q18: „W nadstawkach”, „W gnieździe”, „Częściowo w gnieździe, częściowo w nadstawkach”, „Trudno ocenić”, „—”;
- Q20: „Brak”, „Grzybica wapienna”, „Zgnilec”, „Choroba woreczkowa”, „Nosemoza”, „Inne” oraz opcjonalne pole tekstowe „Inne objawy”;
- Q21b: „Naturalny osyp na dennicy”, „Test cukrem pudrem”, „Test alkoholem”, „Inne / nie badano”.

Opisy krańców skal 1–10: Q3 (1 = rozstrzelony, 10 = zwarty), Q6 (1 = znacznie wolniejszy, 10 = znacznie szybszy), Q12 (1 = silna agresja, 10 = całkowite spokój), Q13 (1 = biegają i spływają, 10 = spokojnie trzymają się plastra), Q19b (1 = bardzo wolno, 10 = bardzo szybko), Q23 (1 = brak kitowania, 10 = bardzo silne kitowanie), ocena ogólna (1 = bardzo słaba, 10 = bardzo dobra).

---

### Requirement: Zapis przeglądu jako normalnej notatki
Formularz SHALL NOT zapisywać odpowiedzi automatycznie. Przycisk **„Zapisz przegląd”** SHALL tworzyć dokładnie jedną nową notatkę w `hives/{hiveId}/notes` przez istniejący mechanizm notatek, z autorem bieżącym użytkownikiem i znacznikiem czasu. Data przeglądu SHALL być wymagana, domyślnie dzisiejsza i SHALL NOT być przyszła. Zapis SHALL NOT tworzyć nowej kolekcji, dokumentu oceny ani ukrytych pól. Po sukcesie formularz SHALL się wyczyścić; po błędzie SHALL zachować dane.

#### Scenario: Zapis tworzy notatkę
- **WHEN** użytkownik wypełni formularz i kliknie „Zapisz przegląd”
- **THEN** w `hives/{hiveId}/notes` powstaje jedna nowa notatka
- **AND** notatka ma autora bieżącego użytkownika i znacznik czasu
- **AND** notatka pojawia się w istniejącej sekcji „Notatki”

#### Scenario: Zapis bez kompletu odpowiedzi
- **WHEN** użytkownik poda tylko datę przeglądu i kliknie „Zapisz przegląd”
- **THEN** zapis jest dozwolony
- **AND** notatka zawiera wszystkie pytania z „—” w miejscach bez odpowiedzi

#### Scenario: Data przyszła jest odrzucana
- **WHEN** użytkownik ustawi datę przeglądu późniejszą niż dzisiaj
- **THEN** formularz pokazuje błąd przy dacie
- **AND** notatka nie zostaje utworzona

#### Scenario: Brak automatycznego zapisu
- **WHEN** użytkownik zmienia odpowiedzi, nie klikając „Zapisz przegląd”
- **THEN** żadna notatka ani dokument Firestore nie zostają zapisane z powodu samej zmiany odpowiedzi

#### Scenario: Sukces czyści formularz
- **WHEN** zapis notatki zakończy się sukcesem
- **THEN** odpowiedzi formularza są wyczyszczone, a data wraca do dzisiejszej
- **AND** sekcja pozostaje otwarta i pokazuje potwierdzenie

#### Scenario: Błąd zachowuje dane
- **WHEN** zapis notatki zakończy się błędem
- **THEN** wszystkie wpisane odpowiedzi pozostają w formularzu
- **AND** użytkownik widzi komunikat błędu

#### Scenario: Zwijanie nie czyści szkicu
- **WHEN** użytkownik wypełni część formularza, zwinie sekcję i ponownie ją rozwinie
- **THEN** wcześniejsze odpowiedzi nadal są widoczne
- **AND** nie nastąpił zapis do Firestore ani `localStorage`

#### Scenario: Każdy zapis to nowa notatka
- **WHEN** użytkownik zapisze przegląd dwa razy
- **THEN** w notatkach ula znajdują się dwie osobne notatki z przeglądem
- **AND** żadna z nich nie jest nadpisywana przez drugą

#### Scenario: Edycja i usuwanie notatki
- **WHEN** użytkownik edytuje lub usuwa notatkę z przeglądem
- **THEN** używa istniejących akcji notatek
- **AND** aplikacja nie próbuje synchronizować zmian z osobnym dokumentem oceny

---

### Requirement: Stały format notatki
Notatka z przeglądem SHALL zaczynać się od znacznika `[BeeLog ocena hodowlana v1]` i SHALL używać stabilnych kluczy w formacie `[KLUCZ] etykieta: wartość`, zgodnie z regułami formatu notatki poniżej. Etykiety SHALL być tłumaczone, a klucze SHALL pozostawać stałe. Wszystkie klucze SHALL być obecne w każdej notatce, a brak odpowiedzi SHALL być zapisany jako „—”.

#### Scenario: Znacznik i klucze w notatce
- **WHEN** użytkownik zapisze przegląd
- **THEN** pierwsza linia notatki to `[BeeLog ocena hodowlana v1]`
- **AND** notatka zawiera wszystkie klucze z wymaganego zestawu

#### Scenario: Braki jako „—”
- **WHEN** użytkownik nie odpowie na pytanie
- **THEN** odpowiadający mu klucz w notatce ma wartość „—”
- **AND** klucz nie jest pomijany

#### Scenario: Format listy pożytków
- **WHEN** użytkownik doda pożytki „rzepak” 12 kg i „akacja” 8 kg
- **THEN** `[Q17]` zawiera `rzepak: 12 kg; akacja: 8 kg`
- **AND** `[Q17T]` zawiera `20`

#### Scenario: Uwagi na końcu
- **WHEN** użytkownik wpisze wieloliniowe uwagi
- **THEN** `[UWAGI]` jest ostatnim kluczem notatki
- **AND** parser może odczytać całą pozostałą treść jako uwagi

**Klucze i reguły formatu notatki**

Klucze notatki: `[DATA]`, `[OCENA]`, `[REKOMENDACJA]`, `[Q1]`–`[Q23]`, `[Q9a]`, `[Q9b]`, `[Q16a]`, `[Q16b]`, `[Q17]`, `[Q17T]`, `[Q19a]`, `[Q19b]`, `[Q20I]`, `[Q21a]`, `[Q21b]`, `[UWAGI]`. Wartość to tekst po pierwszym `": "` za kluczem albo po `]`, gdy separatora brak. `[Q17]` przechowuje `nazwa: masa kg; nazwa: masa kg` albo „—”, a `[Q17T]` obliczoną sumę albo „—”. `[Q20]` przechowuje opcje rozdzielone przecinkami, a `[Q20I]` opcjonalny tekst „Inne”. `[UWAGI]` jest ostatnim kluczem i przechowuje całą pozostałą treść, w tym wiele linii. Wszystkie klucze są obecne w każdej notatce, także z „—”.

---

### Requirement: Format pliku CSV
Plik CSV SHALL być szeroki i SHALL zawierać jeden wiersz na notatkę z przeglądem. SHALL zawierać daty, identyfikatory i nazwy pasieczyska oraz ula, identyfikator notatki, autora, wszystkie pytania, ocenę, rekomendację i uwagi. SHALL używać UTF-8 z BOM, separatora `;`, końców CRLF i escapowania pól zgodnego z istniejącym eksportem. Wiersze SHALL być sortowane rosnąco po dacie przeglądu, potem po nazwie pasieczyska i ula.

#### Scenario: Kolumny i kolejność
- **WHEN** eksport zawiera co najmniej jeden przegląd
- **THEN** CSV ma kolumny i kolejność określone w tabeli kolumn
- **AND** pytania wieloczęściowe mają osobne kolumny dla każdej części

#### Scenario: Kodowanie i escapowanie
- **WHEN** pole zawiera średnik, cudzysłów albo znak nowej linii
- **THEN** pole jest ujęte w cudzysłowy, a wewnętrzne cudzysłowy są podwojone
- **AND** plik zaczyna się od BOM UTF-8 i używa separatora `;` oraz końców CRLF

#### Scenario: Sortowanie wierszy
- **WHEN** CSV zawiera przeglądy z różnych dat i uli
- **THEN** wiersze są posortowane rosnąco po dacie przeglądu
- **AND** przy równej dacie sortowanie używa nazwy pasieczyska, a następnie nazwy ula

**Kolumny CSV**

CSV jest szeroki: jedna notatka z przeglądem = jeden wiersz. Kolumny: data przeglądu, data zapisu, identyfikator i nazwa pasieczyska, identyfikator i nazwa ula, identyfikator notatki, autor, Q1–Q23 z podpolami, ocena ogólna, rekomendacja i uwagi. Q17 daje kolumnę listy pożytków i kolumnę łącznej masy. Plik używa UTF-8 z BOM, separatora `;`, końców linii CRLF i escapowania pól zgodnego z istniejącym eksportem CSV. Wiersze są sortowane rosnąco po dacie przeglądu, a następnie po nazwie pasieczyska i ula.

---

### Requirement: Eksport bieżącego ula
W rozwiniętej sekcji **„Przegląd do oceny”** SHALL być widoczny przycisk **„Eksportuj dane z oceny”**, który otwiera okno **„Od”/„Do”**. Eksport SHALL obejmować wyłącznie bieżący ul, SHALL filtrować włącznie po dacie przeglądu z fallbackiem na datę zapisu i SHALL generować CSV przez istniejący mechanizm pobierania. Brak danych SHALL pokazywać komunikat bez pustego pliku. Kolumny SHALL odpowiadać wymaganiu **„Format pliku CSV”**.

#### Scenario: Otwarcie okna eksportu ula
- **WHEN** użytkownik kliknie „Eksportuj dane z oceny” w sekcji oceny
- **THEN** otwiera się okno z polami „Od” i „Do”
- **AND** domyślny zakres obejmuje od 1 stycznia bieżącego roku do dzisiaj

#### Scenario: Eksport tylko bieżącego ula
- **WHEN** użytkownik potwierdzi eksport dla bieżącego ula
- **THEN** CSV zawiera wyłącznie przeglądy tego ula
- **AND** przeglądy innych uli nie są uwzględnione

#### Scenario: Zakres włączny
- **WHEN** użytkownik ustawi „Od” i „Do” równe dacie przeglądu
- **THEN** ten przegląd jest uwzględniony w eksporcie
- **AND** przeglądy spoza zakresu nie są uwzględnione

#### Scenario: Filtr po dacie przeglądu
- **WHEN** przegląd ma datę wcześniejszą niż data zapisu notatki
- **THEN** eksport kwalifikuje go według daty przeglądu
- **AND** używa daty zapisu tylko wtedy, gdy data przeglądu jest nieczytelna

#### Scenario: Nieprawidłowy zakres
- **WHEN** użytkownik ustawi „Do” wcześniejsze niż „Od” lub poda nieprawidłową datę
- **THEN** okno pokazuje błąd i nie generuje pliku

#### Scenario: Brak przeglądów w zakresie
- **WHEN** w wybranym zakresie nie ma notatek z przeglądem
- **THEN** aplikacja pokazuje komunikat o braku danych
- **AND** nie pobiera pustego pliku

#### Scenario: Nazwa pliku
- **WHEN** eksport bieżącego ula zostanie wygenerowany
- **THEN** nazwa pliku zawiera identyfikator ula oraz zakres dat
- **AND** nazwa nie zawiera znaków niebezpiecznych dla systemu plików

---

### Requirement: Eksport wszystkich uli w ocenie z Ustawień
W Ustawieniach, w sekcji **Pasieczyska towarowe** pod przełącznikiem oceny, SHALL być widoczny przycisk **„Eksportuj dane z oceny”** dla wszystkich uli w ocenie. Przycisk SHALL być aktywny tylko przy włączonej ocenie globalnej. Eksport SHALL obejmować wszystkie ule towarowe użytkownika ze wszystkich pasieczysk, ale wyłącznie te z `breedingEvaluationEnabled == true`; ule bez flagi SHALL być pomijane. Kolumny SHALL odpowiadać wymaganiu **„Format pliku CSV”**.

#### Scenario: Przycisk w Ustawieniach
- **WHEN** użytkownik włączy globalną ocenę hodowlaną
- **THEN** w sekcji Pasieczyska towarowe widzi przycisk „Eksportuj dane z oceny” dla wszystkich uli w ocenie
- **AND** przycisk jest nieaktywny, gdy globalna ocena jest wyłączona

#### Scenario: Zakres wszystkich pasieczysk
- **WHEN** użytkownik ma ule w ocenie w więcej niż jednym pasieczysku towarowym i uruchomi eksport z Ustawień
- **THEN** CSV zawiera przeglądy uli z wszystkich tych pasieczysk
- **AND** każdy wiersz wskazuje pasieczysko i ul

#### Scenario: Pominięcie uli bez flagi
- **WHEN** ul towarowy ma starsze notatki z oceną, ale obecnie nie ma zaznaczonego „Ul w ocenie”
- **THEN** jego przeglądy nie są uwzględnione w eksporcie z Ustawień

#### Scenario: Uwzględnienie tylko uli towarowych
- **WHEN** użytkownik uruchomi eksport z Ustawień
- **THEN** eksport nie zawiera ulików weselnych ani innych typów uli
- **AND** zawiera wyłącznie ule towarowe z aktywną flagą oceny

#### Scenario: Wspólny filtr daty
- **WHEN** użytkownik ustawi zakres dat w eksporcie z Ustawień
- **THEN** filtr działa włącznie i używa daty przeglądu, a w razie braku — daty zapisu notatki
- **AND** przeglądy spoza zakresu nie trafiają do CSV

#### Scenario: Brak danych w zakresie
- **WHEN** żaden ul w ocenie nie ma przeglądów w wybranym zakresie
- **THEN** aplikacja pokazuje komunikat o braku danych
- **AND** nie pobiera pustego pliku

---

### Requirement: Bezpieczeństwo, prywatność i trwałość danych
Funkcja SHALL korzystać wyłącznie z istniejących autoryzowanych odczytów i zapisów Cloud Firestore. SHALL NOT tworzyć publicznego dostępu, nowych kolekcji, Cloud Functions ani ukrytych pól w notatkach. Notatki z oceną SHALL podlegać tym samym zasadom co inne notatki. Wyłączenie funkcji SHALL NOT usuwać flag ani notatek. Eksport SHALL obejmować wyłącznie dane dostępne w istniejących regułach.

#### Scenario: Brak dostępu do edycji
- **WHEN** użytkownik bez uprawnień do edycji ula próbuje zmienić flagę oceny lub dodać notatkę
- **THEN** reguły Firestore odmawiają operacji
- **AND** aplikacja nie pokazuje tej akcji jako dostępnej

#### Scenario: Brak publicznego dostępu
- **WHEN** użytkownik nie jest zalogowany lub nie ma dostępu do pasieczyska
- **THEN** nie może odczytać flagi oceny, notatek z oceną ani wyeksportować CSV

#### Scenario: Wyłączenie nie usuwa danych
- **WHEN** użytkownik wyłączy globalną ocenę lub flagę ula
- **THEN** notatki z oceną pozostają w Firestore i w sekcji „Notatki”
- **AND** ponowne włączenie nie odtwarza ich z zewnętrznego źródła, tylko pokazuje istniejące dane

---

### Requirement: Dostępność, języki i motywy
Wszystkie nowe etykiety, opcje, komunikaty, nagłówki CSV i opisy SHALL być dostępne w języku polskim i angielskim i SHALL zmieniać się natychmiast po zmianie języka. Kontrolki SHALL być obsługiwane z klawiatury, SHALL mieć czytelny fokus i obszar aktywacji co najmniej 44 px. Okno eksportu SHALL mieć `role="dialog"`, tytuł, początkowe skupienie, zamykanie Escape i powrót fokusu. Widok SHALL zachowywać czytelność w obu motywach i na wąskich ekranach.

#### Scenario: Przełączanie języka
- **WHEN** użytkownik zmieni język z polskiego na angielski
- **THEN** wszystkie nowe etykiety, opcje, przyciski, komunikaty i nagłówki CSV są w języku angielskim
- **AND** stabilne klucze notatki pozostają niezmienione

#### Scenario: Obsługa klawiatury
- **WHEN** użytkownik porusza się klawiaturą po checkboxach, nagłówku sekcji, formularzu i oknie eksportu
- **THEN** wszystkie akcje są osiągalne, fokus jest widoczny, a Enter lub Space aktywują kontrolki

#### Scenario: Zamknięcie okna eksportu
- **WHEN** użytkownik naciśnie Escape w oknie eksportu
- **THEN** okno zamyka się bez generowania pliku
- **AND** fokus wraca do przycisku, który otworzył okno

#### Scenario: Tryb ciemny i wąski ekran
- **WHEN** użytkownik otworzy formularz lub okno eksportu w trybie ciemnym na wąskim ekranie
- **THEN** tekst, pola, przyciski i komunikaty mają czytelny kontrast
- **AND** formularz nie wychodzi poza ekran i pozostaje przewijalny
