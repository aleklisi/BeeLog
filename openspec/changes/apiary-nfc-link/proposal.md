# Proposal: Dodanie linku NFC dla danego pasieczyska

## Why
W aplikacji BeeLog obsługa tagów/linków NFC działa dla uli i ulików, a w notatkach pojawia się też pomysł na publiczną stronę pasieki (`/nazwa_pasieki`) oraz dynamiczne kody QR mapowane do linków NFC. Dodanie możliwości przypisania lub zapisania linku NFC bezpośrednio dla danego pasieczyska pozwala szybko identyfikować całe pasieczysko tagiem NFC w terenie, skrócić nawigację do jego uli oraz spiąć pasieczysko z pozostałymi funkcjami NFC/QR.

## What Changes
- Dodanie opcjonalnego pola `nfcLink` do modelu i dokumentu pasieczyska, analogicznie do `nfcLink` w ulach i ulikach.
- Automatyczne generowanie domyślnego linku `baseUrl + '#apiary/' + apiaryId`, gdy pole jest puste; wartość jest zapisywana w Firestore tylko wtedy, gdy użytkownik jawnie przypisze lub wyczyści link.
- Rozszerzenie ustawień/edycji pasieczyska o pole linku NFC, przycisk kopiowania, czyszczenia oraz odczyt i zapis fizycznego tagu przez Web NFC (z fallbackiem ręcznym).
- Obsługa deep linku `#apiary/{apiaryId}` w JS i w Elm (w tym oczekujący deep link po zalogowaniu).
- Walidacja: przycinanie białych znaków, unikalność linku wśród pasieczysk użytkownika, ostrzeżenie (bez blokady) przy kolizji z linkiem ula/ulika.
- Zachowanie spójności z ekosystemem BeeLog (Elm MVU, Cloud Firestore, Web NFC API, tryb jasny i ciemny `dark:`, i18n PL/EN, testy `make test_openspec`, `make elm_test`, `make e2e_test`, `make rules_test`).

## Decisions

### Model i trwałość
- `Types.Core.Apiary` otrzymuje pole `nfcLink : String` (nie `Maybe String`), aby zachować spójność z `Hive.nfcLink` i `UlikWeselny.nfcLink`. Brak wartości w dokumencie jest dekodowany jako `""`.
- Wartość domyślna jest wyliczana w warstwie odczytu: `baseUrl + '#apiary/' + apiary.id`, gdzie `baseUrl` to adres aplikacji bez fragmentu (`window.location.href.split('#')[0]`). Wzorzec jest identyczny z domyślnym linkiem ula/ulika.
- Do Firestore zapisujemy `nfcLink` tylko w wyniku jawnej akcji użytkownika (przypisanie, edycja, wyczyszczenie). Samo otwarcie pasieczyska nie tworzy zapisu.
- Wyczyszczenie pola zapisuje `nfcLink = ""`; interfejs nadal pokazuje wygenerowany link domyślny jako wartość roboczą, ale nie utrwala go automatycznie.
- Link może być dowolnym adresem URL lub identyfikatorem tagu. Wartości spoza aplikacji BeeLog są przechowywane bez zmian; akcja „otwórz” jest dostępna wyłącznie dla adresów aplikacji (`baseUrl` + `#apiary/...`, `#hive/...`, `#ulik/...`, `#breeding-frame/...` lub publiczna ścieżka strony pasieki).

### Interfejs użytkownika
- Link NFC pasieczyska jest edytowalny w istniejącym modalu edycji pasieczyska oraz w widoku ustawień/konfiguracji pasieczyska. Edycja jest dostępna wyłącznie dla właściciela (`adminId == uid`), zgodnie z regułami Firestore.
- Sekcja zawiera: pole tekstowe, przycisk „📋 Kopiuj link do NFC”, przycisk „Wyczyść”, przycisk „📖 Odczytaj tag NFC” i „✍️ Zapisz tag NFC”.
- Odczyt i zapis NFC używają Web NFC (`NDEFReader`) przez porty Elm → JS. Przyciski są widoczne tylko po wykryciu wsparcia (`'NDEFReader' in window`); w przeciwnym razie widoczny jest komunikat „Ta przeglądarka nie obsługuje Web NFC. Wpisz lub skopiuj link ręcznie.”.
- Gdy Web NFC jest niedostępny, użytkownik nadal może wpisać link ręcznie, skopiować go i wyczyścić. Nie ma blokady zapisu pasieczyska z powodu braku NFC.
- Wszystkie akcje NFC korzystają z istniejącej niebieskiej stylizacji `Ui.Nfc` (`ui-btn-nfc`) w trybie jasnym i ciemnym, z czytelnym stanem hover i focus.
- Operacje asynchroniczne pokazują stan „Odczytuję…”, „Zapisuję…” i wynik (sukces/błąd) w komunikatach aplikacji. Anulowanie skanowania lub odmowa uprawnień nie zmienia zapisanego linku.
- Wszystkie nowe teksty przechodzą przez i18n (PL/EN); układ jest responsywny i dostępny dotykowo.

### Walidacja i unikalność
- Wartość jest przycinana (`String.trim`) przed zapisem i porównaniem.
- Link musi być unikalny wśród pasieczysk danego użytkownika (porównanie po przyciętej wartości). Duplikat w obrębie pasieczysk blokuje zapis i pokazuje błąd przy polu.
- Link może kolidować z linkiem ula, ulika lub ramki hodowlanej. Taka kolizja nie blokuje zapisu, ale pokazuje ostrzeżenie „Ten link jest już używany przez inny zasób. Zapis może utrudnić rozróżnienie skanów.”.
- Pusty link jest dozwolony i oznacza powrót do linku domyślnego.

### Deep link i nawigacja
- `frontend/src/index.js` rozpoznaje `#apiary/{apiaryId}` w obsłudze `hashchange` i przekazuje go do Elma przez istniejący port `hashChanged`.
- `Main.elm` obsługuje `#apiary/{apiaryId}` w `init` (flaga `initialHash`) oraz w `HashChanged`, tworząc nowy wariant `PendingDeepLink = PendingApiary String`.
- Zalogowany użytkownik z dostępem do pasieczyska przechodzi do widoku listy uli/ulików tego pasieczyska (zgodnie z `apiaryType`), z ustawionym `apiaryId` i nazwą.
- Niezalogowany użytkownik zapisuje oczekujący deep link i po zalogowaniu oraz wczytaniu pasieczysk otwiera pasieczysko, o ile należy do niego; w przeciwnym razie pokazuje „Nie znaleziono pasieczyska” i pozostaje w bieżącym widoku.
- Deep link do nieistniejącego lub usuniętego pasieczyska nie może prowadzić do pustego ekranu: aplikacja pokazuje komunikat i wraca do listy pasieczysk.
- Link zewnętrzny (np. `https://example.com/tag/123`) nie jest automatycznie otwierany w aplikacji; jest tylko przechowywany i kopiowany.

### Bezpieczeństwo i uprawnienia
- Zapis `nfcLink` odbywa się przez istniejące reguły `pasieczyska/{id}`: tylko właściciel (`adminId == request.auth.uid`) może tworzyć, aktualizować i usuwać.
- Link NFC nie zawiera danych osobowych innych niż identyfikator pasieczyska; nie jest publicznie czytany przez reguły Firestore.
- Aplikacja nie zapisuje linku do logów analitycznych ani nie wysyła go do zewnętrznych usług.

### Testy
- Testy jednostkowe Elm: dekodowanie dokumentu bez `nfcLink` daje `""`; generowanie linku domyślnego; przycinanie; walidacja unikalności wśród pasieczysk; wykrywanie kolizji między typami; parsowanie `#apiary/{id}` i niepoprawnych wariantów.
- Testy E2E: przypisanie linku, kopiowanie, wyczyszczenie, ponowne otwarcie pasieczyska, deep link po zalogowaniu, komunikat o braku Web NFC, próba duplikatu.
- Testy reguł Firestore: właściciel może zapisać `nfcLink`, inny użytkownik nie może; odczyt bez logowania jest zabroniony.
- Testy wizualne/komponentowe: niebieska stylizacja NFC, tryb ciemny, i18n PL/EN, układ mobilny.

## Capabilities

### New Capabilities
- `apiary-nfc-link`: NFC link assignment and deep-link navigation for apiaries.

### Modified Capabilities
- None.

## Impact
- Affected specs: `apiary-nfc-link` (nowa zdolność), `nfc-and-data` (spójność stylizacji i modelu linków), `main-navigation` (wejście z deep linku bez zmian w menu).
- Affected code: `frontend/src/Types/Core.elm`, `frontend/src/Types/Decoders.elm`, `frontend/src/Main.elm`, `frontend/src/index.js`, `frontend/src/Views/ApiaryList.elm`, `frontend/src/Views/Settings.elm` (jeśli edycja pasieczyska jest tam dostępna), `frontend/src/I18n.elm`, `frontend/src/Ui/Components.elm`, `firestore.rules` (bez zmian, jeśli istniejące reguły wystarczają), testy `frontend/tests/*`, `e2e/*`, `scripts/firestore-rules-test.mjs`.
- Brak nowych zależności npm. Wymagane jest jedynie rozszerzenie istniejących portów NFC/JS.
- Ryzyko: różnice w wsparciu Web NFC (Chrome Android vs iOS/Safari/desktop) — mitygowane fallbackiem ręcznym i komunikatem.

## Pytania i odpowiedzi

1. **Czy „otwórz link” ma być osobnym przyciskiem?** Wymagania dopuszczają kopiowanie i otwarcie w nowej karcie, ale nie przesądzają, czy UI potrzebuje przycisku „Otwórz”. Rekomendacja: pominąć go w MVP i zostawić kopiowanie + skanowanie NFC; dodać później, jeśli pojawi się potrzeba.
2. **Czy skan NFC ma akceptować wyłącznie rekordy URL/text?** Rekomendacja: tak — odczytywać pierwszy rekord `text` lub `url`; inne typy ignorować z komunikatem „Tag nie zawiera linku tekstowego”. Do potwierdzenia przy implementacji.
3. **Czy link NFC pasieczyska ma domyślnie wskazywać publiczną stronę pasieki, gdy jest opublikowana?** Obecna decyzja: nie — domyślnie `#apiary/{id}`. Publiczna strona jest osobną funkcją (`apiary-public-page-and-directory`) i może być wybrana ręcznie.
4. **Czy unikalność ma ignorować wielkość liter?** Rekomendacja: porównywać dokładnie po `trim`, bez normalizacji wielkości liter, ponieważ adresy URL mogą być wrażliwe na wielkość liter w ścieżce. Do potwierdzenia, jeśli pojawią się fałszywe duplikaty.

Rozstrzygnięcia: w MVP pomijamy osobny przycisk „Otwórz”; skaner przyjmuje pierwszy rekord URL lub text, a inne typy zgłasza jako nieobsługiwane. Link domyślny pozostaje `#apiary/{id}`, niezależnie od publikacji profilu. Unikalność porównuje wartości po `trim`, z rozróżnianiem wielkości liter.
