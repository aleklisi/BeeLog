# Notatki i pytania — kolory przycisków w widokach towarowych

## Potwierdzone decyzje
- Nie wprowadzamy nowej palety ani nowych ról; używamy istniejących `Ui.Components.ButtonRole`.
- Ciemnozielony: tworzenie, zmiana nazwy, zapis, powrót/nawigacja w widokach pasieczysk i uli; to zakresowy wyjątek od ogólnej drugorzędowej/neutralnej nawigacji z `ui-theme-colors`.
- Czerwony: usuwanie ula, pasieczyska i korpusu.
- Anulowanie: rola drugorzędna/neutralna, **nie czerwona**. To koryguje wcześniejszą propozycję.
- Niebieski: NFC; brązowy: dyktowanie notatek.
- Zmiana kolejności: neutralna powierzchnia, widoczny uchwyt `⠿`, kursor `grab/grabbing`, pierścień fokusu; nie tylko kolor.
- Stany nieaktywne/ładowania: obniżona intensywność, czytelny tekst, `disabled`/`aria-disabled`, brak ponownego kliknięcia.
- Zakres: lista pasieczysk, lista uli, szczegóły ula, szczegóły ulika oraz modale z nimi powiązane.
- Duża część wymagań jest już opisana w specyfikacjach głównych; ta zmiana weryfikuje luki i porządkuje implementację, a nie tworzy nowego systemu kolorów.

## Rozstrzygnięte pytania
- **Role dla ulika weselnego:** zwykłe akcje używają ról wspólnych z ulami towarowymi. Przyciski zmiany stanu zachowują `MatingState`, aby kolory nadal odpowiadały osi czasu `ui-theme-colors`.
- **Dostępność zmiany kolejności:** widoczny uchwyt obsługuje przeciąganie oraz strzałki góra/dół z klawiatury; nie dodajemy widocznych przycisków strzałek, zgodnie z `commercial-hive-ordering`.
- **Stan ładowania:** zmieniamy etykietę (np. „Zapisywanie…”), aby informacja była czytelna także bez animacji; blokujemy ponowne kliknięcie.

## Notatki implementacyjne
- Najpierw sprawdzić, które przyciski w `Views/ApiaryList.elm`, `Views/PasieczyskoTowarowe.elm`, `Views/HiveDetail.elm` i `Views/UlikDetail.elm` nie korzystają z `Ui.actionButton`/`Ui.compactButton` i zastąpić lokalne klasy rolami.
- `Ui.Components` ma już role `Primary`, `Save`, `Secondary`, `Neutral`, `Destructive`, `Nfc`, `Voice`; nie dodawać nowych wariantów, chyba że istniejąca rola naprawdę nie pasuje.
- Anulowanie w modalach często korzysta z `Secondary` lub `Neutral`; upewnić się, że żaden modal nie używa `Destructive` dla anulowania.
- Uchwyt przeciągania w `HiveDetail` używa `Ui.compactButton Ui.Neutral` i atrybutu `data-korpus-drag-handle`; zachować ten wzorzec i dodać `focus-visible:ring`.
- Dla przycisków nieaktywnych sprawdzić, czy globalny styl `button:not(...)` w `styles.css` nie nadpisuje ról; w razie potrzeby dodać wyjątek dla `ui-btn-*` zamiast stylów inline.
- Testy mogą sprawdzać klasy `ui-btn-primary`, `ui-btn-destructive`, `ui-btn-secondary`, `ui-btn-nfc`, `ui-btn-voice` oraz brak `ui-btn-destructive` na anulowaniu.
- Nie zmieniać kolejności ani układu akcji poza poprawą czytelności; zmiana ma charakter wizualno-semantyczny.

## Audyt implementacyjny
- `ApiaryList.elm`: dodawanie i edycja używają `Primary`, zapis w modalu `Save`, usuwanie i potwierdzenie `Destructive`, anulowanie `Secondary`; lista używa `Primary` dla nawigacji.
- `PasieczyskoTowarowe.elm`: tworzenie i powrót używają `Primary`, usuwanie `Destructive`; dodano neutralny, nazwany uchwyt zmiany kolejności.
- `HiveDetail.elm` i `UlikDetail.elm`: zapis `Save`, anulowanie `Secondary`, usuwanie `Destructive`, NFC `Nfc`, dyktowanie `Voice`; nawigacja szczegółów korzysta z `Primary`.
- Dialogi utworzenia/zmiany nazwy i usuwania w `Main.elm` zachowują role zapisu, anulowania i potwierdzenia; kopiowanie linku NFC w edycji pasieki używa `Nfc`.
- Audyt `frontend/src/styles.css` wykazał, że globalny fallback `button:not(...)` obejmował także `ui-btn-primary` i `save-action`; wykluczono role jawnie. Wspólne reguły `:focus-visible` obejmują wszystkie przyciski i rozróżniają oba motywy.
- Ule komercyjne i korpusy zachowują przeciąganie wskaźnikiem. Ich neutralne uchwyty obsługują też strzałki góra/dół; nie dodano widocznych przycisków strzałek wbrew `commercial-hive-ordering`.
- Wymagania są wizualne i lokalne dla klienta; zmiana nie dotyczy modelu danych, Firestore, uprawnień, offline ani kosztu odczytów/zapisów. Testy Elm i E2E obejmują role, anulowanie, focus, reorder i wyłączony/ładujący przycisk NFC.

## Grill me — wynik przeglądu 2026-12-05

### Decyzje potwierdzone
- **Nawigacja:** zachować potwierdzoną ciemnozieloną rolę główną w widokach pasieczysk i uli. Doprecyzowano `ui-theme-colors`, aby reguła drugorzędowej/neutralnej nawigacji była domyślna, a bardziej szczegółowe wymagania widoku miały pierwszeństwo. Źródła: `openspec/specs/apiary-views/spec.md`, wcześniejsza decyzja w tym pliku oraz delta `commercial-hives-button-colors`.
- **Zmiany stanów uliku:** wybrano zachowanie roli `MatingState` i kolorów zgodnych z osią czasu. Dotyczy wyłącznie akcji zmieniających stan; pozostałe akcje uliku korzystają z mapowania ról wspólnego z ulami towarowymi. Źródła: odpowiedź użytkownika z 2026-12-05, `openspec/specs/ui-theme-colors/spec.md` i `frontend/src/Views/UlikDetail.elm`.
- **Kolejność:** używać neutralnego uchwytu z drag-and-drop i obsługą klawiszy góra/dół, bez osobnych widocznych przycisków strzałek. Źródła: `openspec/specs/commercial-hive-ordering/spec.md`, `frontend/src/Views/PasieczyskoTowarowe.elm` i `frontend/src/Views/HiveDetail.elm`.

### Zakres i ryzyka
- Przepływ użytkownika: pokryty scenariuszami ról, anulowania bez usunięcia, fokusowania i reorderu; testy z `e2e/component-standards.spec.js`.
- Model danych i Firestore: bez zmiany modelu ani reguł. Reorder używa istniejącego zapisu kolejności w `frontend/src/Main.elm`; obsługa klawiatury korzysta z tej samej ścieżki.
- Uprawnienia i bezpieczeństwo: bez zmiany granic dostępu lub operacji backendowych.
- Błędy i stany brzegowe: minimalna liczba korpusów blokuje usunięcie, a anulowanie potwierdzenia nie usuwa elementu; stany wyłączenia/ładowania są sprawdzane w E2E.
- Offline, PWA, urządzenia mobilne i tryb ciemny: bez zmiany synchronizacji offline/PWA; uchwyty są obsługiwane klawiaturą i dotykiem, a kontrast i focus w obu motywach objęto testami UI.
- Wydajność i koszt: brak nowych odczytów; klawiaturowe przestawienie wykonuje ten sam zapis kolejności co przeciąganie.
- Testy i akceptacja: `make elm_test`, `make e2e_test` i ścisła walidacja OpenSpec.

### Pytania otwarte
Brak. Rozstrzygnięcie roli `MatingState` zatwierdził użytkownik; nie pozostały decyzje blokujące.
