# Proposal: Dodanie linku NFC dla danego pasieczyska

## Why
W aplikacji BeeLog obsługa tagów/linków NFC działa dla uli i ulików, a w notatkach pojawia się też pomysł na publiczną stronę pasieki (`/nazwa_pasieki`) oraz dynamiczne kody QR mapowane do linków NFC. Dodanie możliwości przypisania lub zapisania linku NFC bezpośrednio dla danego pasieczyska pozwala szybko identyfikować całe pasieczysko tagiem NFC w terenie, skrócić nawigację do jego uli oraz spiąć pasieczysko z pozostałymi funkcjami NFC/QR.

## What Changes
- Automatyczne generowanie stałego linku `baseUrl + '#apiary/' + apiaryId`; nie jest on edytowalny ani zapisywany w Firestore.
- Rozszerzenie ustawień/edycji pasieczyska o pole linku tylko do odczytu, kopiowanie oraz zapis stałego linku na tagu przez Web NFC (z ręcznym kopiowaniem jako fallbackiem).
- Obsługa deep linku `#apiary/{apiaryId}` w JS i w Elm (w tym oczekujący deep link po zalogowaniu).
- Link jest deterministyczny i odrębny dla każdego identyfikatora pasieki.
- Zachowanie spójności z ekosystemem BeeLog (Elm MVU, Cloud Firestore, Web NFC API, tryb jasny i ciemny `dark:`, i18n PL/EN, testy `make test_openspec`, `make elm_test`, `make e2e_test`, `make rules_test`).

## Decisions

1. Link pasieki jest stały: `baseUrl#apiary/{id}`. Pole jest tylko do odczytu; użytkownik może skopiować link lub zapisać go na tagu, ale nie może go zmienić, wyczyścić ani wczytać z tagu. Wcześniejsze wartości Firestore są ignorowane. (Potwierdzone przez użytkownika 2026-12-04.)

### Model i trwałość
- `Types.Core.Apiary` otrzymuje pole `nfcLink : String` (nie `Maybe String`), aby zachować spójność z `Hive.nfcLink` i `UlikWeselny.nfcLink`. Brak wartości w dokumencie jest dekodowany jako `""`.
- Link jest wyliczany jako `baseUrl + '#apiary/' + apiary.id`, gdzie `baseUrl` to adres aplikacji bez fragmentu (`window.location.href.split('#')[0]`). Wartość jest tylko do odczytu i nie jest zapisywana w dokumencie pasieki.
- Wcześniej zapisane pola `nfcLink` są ignorowane; link wynika zawsze z identyfikatora pasieki.

### Interfejs użytkownika
- Link NFC pasieczyska jest wyświetlany jako pole tylko do odczytu w istniejącym modalu edycji. Zawiera przyciski „📋 Kopiuj link do NFC” i „✍️ Zapisz tag NFC”.
- Zapis NFC używa Web NFC (`NDEFReader`) przez porty Elm → JS. Przycisk jest widoczny tylko po wykryciu wsparcia (`'NDEFReader' in window`); w przeciwnym razie widoczny jest komunikat o ręcznym kopiowaniu.
- Gdy Web NFC jest niedostępny, użytkownik nadal może skopiować link. Nazwa pasieki pozostaje edytowalna niezależnie od obsługi NFC.
- Wszystkie akcje NFC korzystają z istniejącej niebieskiej stylizacji `Ui.Nfc` (`ui-btn-nfc`) w trybie jasnym i ciemnym, z czytelnym stanem hover i focus.
- Operacje zapisu asynchronicznego pokazują stan „Zapisuję…” i wynik (sukces/błąd) w komunikatach aplikacji. Błąd nie zmienia linku pasieki.
- Wszystkie nowe teksty przechodzą przez i18n (PL/EN); układ jest responsywny i dostępny dotykowo.

### Link
- Link jest deterministyczny dla identyfikatora pasieki; nie wymaga walidacji duplikatów ani zapisu przez użytkownika.

### Deep link i nawigacja
- `frontend/src/index.js` rozpoznaje `#apiary/{apiaryId}` w obsłudze `hashchange` i przekazuje go do Elma przez istniejący port `hashChanged`.
- `Main.elm` obsługuje `#apiary/{apiaryId}` w `init` (flaga `initialHash`) oraz w `HashChanged`, tworząc nowy wariant `PendingDeepLink = PendingApiary String`.
- Zalogowany użytkownik z dostępem do pasieczyska przechodzi do widoku listy uli/ulików tego pasieczyska (zgodnie z `apiaryType`), z ustawionym `apiaryId` i nazwą.
- Niezalogowany użytkownik zapisuje oczekujący deep link i po zalogowaniu oraz wczytaniu pasieczysk otwiera pasieczysko, o ile należy do niego; w przeciwnym razie pokazuje „Nie znaleziono pasieczyska” i pozostaje w bieżącym widoku.
- Deep link do nieistniejącego lub usuniętego pasieczyska nie może prowadzić do pustego ekranu: aplikacja pokazuje komunikat i wraca do listy pasieczysk.
- Link pasieki zawsze wskazuje `#apiary/{apiaryId}`; nie przyjmuje linków zewnętrznych.

### Bezpieczeństwo i uprawnienia
- Link nie jest zapisywany jako pole `nfcLink` w Firestore. Dostęp do pasieki nadal podlega istniejącym regułom właściciela.
- Aplikacja nie zapisuje linku do logów analitycznych ani nie wysyła go do zewnętrznych usług.

### Testy
- Testy jednostkowe Elm: dekodowanie dokumentu bez `nfcLink` daje `""`; link jest generowany z `baseUrl` i identyfikatora; parsowanie `#apiary/{id}` i niepoprawnych wariantów.
- Testy E2E: link jest tylko do odczytu, nie ma akcji czyszczenia ani odczytu tagu, kopiowanie jest dostępne, a edycja nazwy nie zapisuje linku.
- Testy reguł Firestore: kontrola dostępu do dokumentu pasieki pozostaje zgodna z istniejącymi regułami; link nie jest zapisywany jako pole.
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
3. **Czy link NFC pasieczyska ma domyślnie wskazywać publiczną stronę pasieki, gdy jest opublikowana?** Nie — wskazuje `#apiary/{id}` i nie jest edytowalny.

Rozstrzygnięcia: w MVP pomijamy osobny przycisk „Otwórz”. Użytkownik potwierdził, że link pasieki ma być stały i nieedytowalny: `baseUrl#apiary/{id}`. Można go skopiować i zapisać na tagu NFC, ale odczyt tagu nie zmienia linku pasieki. Wcześniej zapisane niestandardowe wartości `nfcLink` są ignorowane.
