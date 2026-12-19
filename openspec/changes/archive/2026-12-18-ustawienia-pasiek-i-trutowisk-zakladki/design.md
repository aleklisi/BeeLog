# Design: Zakładki „Ustawienia” i placeholder „Zbor” w pasiekach towarowych oraz „Ustawienia” w trutowiskach

## Kontekst architektoniczny

- Widok pasieki towarowej (`frontend/src/Views/PasieczyskoTowarowe.elm`) renderuje pasek zakładek na podstawie `model.commercialHiveSubView` (`CHSubViewHives`, `CHSubViewVarroa`, `CHSubViewPollen` w `frontend/src/Types/Core.elm`). Przełączenie obsługuje `Update.Varroa.updateVarroa` przez `ToggleVarroaSubView`. Stan paska jest częścią płaskiego `Model` i nie jest zapisywany w Firestore.
- Widok trutowiska (`frontend/src/Views/Trutowisko.elm`) obecnie nie ma paska zakładek; zawsze renderuje listę ulików (`ulikListView`) z filtrem stanu i przełącznikiem „Tylko wymagające akcji”.
- Edycja pasieczyska towarowego/trutowiska to modal `showEditApiaryModal` w `frontend/src/Views/Modals.elm`, otwierany przez `OpenEditApiaryModal` i zapisywany przez `SubmitUpdateApiary` w `frontend/src/Update/Apiary.elm` (port `jsUpdateApiary`). Dla `trutowisko` modal pokazuje tylko nazwę i link NFC; sekcje warrozy i poławiania są ukryte.
- Zmiana nazwy ulika weselnego to modal `showRenameUlikModal` (`OpenRenameUlikModal`, `SubmitRenameUlik` w `frontend/src/Update/Ulik.elm`), wywoływany przyciskiem ✏️ na karcie ulika w `Trutowisko.elm`.
- Zakładki karty ula towarowego (`Hive/DetailTabs.elm`, `Views/HiveDetail.elm`) i ich stan sesyjny są wzorcem dla rozwiązania: aktywna zakładka w `Model`, przełączenie bez zapisu, reset przy ponownym otwarciu karty/widoku.
- Istniejące etykiety i komunikaty modala są w dużej części w PL z częściowym EN; nowe etykiety zakładek i placeholdera trzeba dodać do `I18n` (np. `I18n.CommercialHives` / `I18n.MatingApiary` lub wspólne `I18n.Common`) zgodnie z konwencją projektu.

## Projektowane rozwiązanie

### 1. Modele i przekazania

- `Types/Core.elm`: dodać `CHSubViewSettings` i `CHSubViewZbor` do `CommercialHiveSubView`; dodać osobny `MatingApiarySubView` (np. `MatingSubViewUliki`, `MatingSubViewSettings`) oraz pole modelu (np. `matingApiarySubView`) z domyślną wartością „Ule”.
- Dodać przekazania `ToggleCommercialSubView apiaryId subView` (lub rozszerzyć `ToggleVarroaSubView`) oraz `ToggleMatingSubView subView`; handler ustawia stan sesyjny, nie zapisuje danych i nie wywołuje portów.
- Dla zakładki ustawień użyć istniejących pól szkicu modala (`editApiaryNameInput`, `editApiaryVarroaMethodInput`, `editApiaryPollenBottomInput`, `editApiaryPollenTopInput`, `editApiaryPollenTrappingEnabled`, `editApiaryPollenError`) oraz istniejącego `showEditApiaryModal` jako kontekstu/identyfikatora edytowanego pasieczyska. Alternatywnie dodać osobny stan `apiarySettingsDraft`, ale bez nowych pól danych Firestore.
- Dla listy ulików w trutowisku użyć istniejącego `showRenameUlikModal`/stanu `renameUlikInput` w zakładce „Ustawienia”; przycisk „Zmień nazwę” otwiera ten sam dialog, a `SubmitRenameUlik` zapisuje jak dotychczas.

### 2. Widok pasieki towarowej

- Rozszerzyć `hiveListView` o dwa przyciski zakładek po istniejących, używając wspólnego helpera `subviewTab` (istniejący styl, `aria-pressed`, `data-testid`). Kolejność: „Ule”, „Monitorowanie warrozy” (gdy globalny module), „Poławianie pyłku” (gdy włączone dla pasieki), „Ustawienia”, „Zbor”.
- `CHSubViewSettings` renderuje zawartość modala edycji pasieczyska jako stronę zakładki: nazwa, metoda warrozy, przełącznik poławiania + warunkowe interwały, link NFC i akcje, Anuluj/Zapisz. Logika walidacji i zapisu jest współdzielona z istniejącym `SubmitUpdateApiary` (lub wydzielona do czystego funkcjonalnego modułu, ale bez zmiany zachowania).
- `CHSubViewZbor` renderuje wyłącznie komunikat-placeholder (PL/EN) bez formularza, listy, wywołań portów i zapisu. Zakładka jest zawsze widoczna w widoku pasieki towarowej i niezależna od `pollenTrappingEnabled`.
- Ustawić domyślną zakładkę `CHSubViewHives` i reset przy `NavigateTo (HiveListView ...)` (analogicznie do istniejącego resetu w `Navigation.navigateToView`).
- Usuń z `ApiaryList.elm` przycisk `OpenEditApiaryModal` ✏️ z karty; zostaw przycisk usuwania i resztę akcji.

### 3. Widok trutowiska

- Dodaj pasek zakładek nad listą/ulikami: „Ule” (lista z istniejącymi filtrami i akcjami) oraz „Ustawienia”. Brak „Zbor”.
- `MatingSubViewSettings` renderuje:
  - nazwę trutowiska i link NFC z akcjami kopiowania/zapisu tagu (bez sekcji warrozy/poławiania), z Anuluj/Zapisz używającymi istniejącej ścieżki aktualizacji pasieczyska;
  - listę ulików trutowiska z nazwami i akcją „Zmień nazwę”, która otwiera istniejący dialog zmiany nazwy; zapis przez istniejący handler. Pusta lista pokazuje istniejący komunikat „Brak ulików w tym trutowisku.”.
- Usuń z `Trutowisko.elm` przycisk `OpenRenameUlikModal` ✏️ z karty ulika; zachowaj 🚚 i 🗑️ oraz alert `(!)`.
- Zapewnić, aby przełączanie zakładek w trutowisku nie powodowało ponownego ładowania danych ani zapisu; lista ulików jest już w `model`.

### 4. Dane, uprawnienia i wydajność

- Brak nowych pól dokumentu pasieczyska/ulika, nowych kolekcji, indeksów i zmian w `firestore.rules`. Użyte są istniejące ścieżki zapisu (`jsUpdateApiary`, handler zmiany nazwy ulika) i dotychczasowe reguły.
- Zapis następuje tylko po kliknięciu „Zapisz” (ustawienia) lub potwierdzeniu istniejącego dialogu zmiany nazwy. Przełączanie zakładek, otwarcie/zamknięcie szkicu i placeholder „Zbor” nie wywołują zapisów.
- Brak nowych zapytań/odczytów: dane pasieczyska i ulików są już wczytane; lista ulików w ustawieniach korzysta z `model.uliki` filtrowanego po `apiaryId`.
- Koszt: zero dodatkowych odczytów/zapisów w normalnym przełączaniu zakładek; maksymalnie jeden istniejący zapis przy rzeczywistej zmianie ustawień/nazwy.

### 5. Przypadki brzegowe i błędy

- Przełącznik poławiania wyłączony: pola interwałów nie są renderowane w szkicu; zapis zachowuje istniejące interwały i nie waliduje ich (zgodnie z obecnym `SubmitUpdateApiary`). Włączenie pokazuje pola i wymaga poprawnych wartości ≥ 1.
- Nieprawidłowy interwał: błąd walidacji, brak zapisu, istniejący komunikat.
- Pusty stan ulików w trutowisku: zakładka „Ustawienia” pokazuje nazwę/NFC i komunikat o braku ulików; brak błędu.
- NFC niewspierane przez przeglądarkę: istniejąca informacja i brak przycisku zapisu tagu; kopiowanie linku pozostaje.
- Nieautoryzowany zapis: dotychczasowy błąd/umożliwienie z reguł Firestore; bez nowych ścieżek.
- Najdłuższe nazwy: istniejące style pól i `overflow-wrap`; brak nowych ograniczeń.
- Przełączanie zakładek ze szkicem niezapisanym: szkic pozostaje w pamięci sesyjnej; brak zapisu; ponowne wejście w „Ustawienia” pokazuje szkic. „Anuluj” odrzuca szkic. Ponowne otwarcie widoku resetuje do „Ule” i czyści szkic (zgodnie z resetem sesyjnym).
- Wylogowanie/utrata połączenia: istniejące zachowanie zapisu i błędów; bez nowych ścieżek offline.

### 6. Dostępność, i18n i responsywność

- Pasek zakładek: przyciski z `aria-pressed`/`aria-selected` zgodnymi ze stanem, obsługą Enter/Space, widocznym fokusem i celem ≥ 44 px; zawijanie bez poziomego przepełnienia.
- Formularz ustawień: etykiety powiązane z polami (`label for`/`id`), komunikaty błędów z `role="alert"` lub istniejącym mechanizmem, dostępne nazewnictwo przycisków zmian nazwy.
- Nowe teksty (zakładki, placeholder, komunikaty) w PL/EN; istniejące komunikaty modala zostają.
- Styli `dark:` i responsywnych używać z istniejących komponentów (`Ui.*`, klasy Tailwind), bez nowych sztywnych szerokości.

### 7. Ryzyka i zależności

- **Konflikty merge'owe:** zmiana dotyka `Types/Core.elm`, `Model`/handlers i widoki pasiek/trutowisk; `refactor-model-by-views` również planuje podział `Model` i widoków. Realizować po refaktorze lub serializować; nie startować równolegle bez rozstrzygnięcia konfliktów.
- **Testy:** kolejność/widoczność zakładek, placeholder, zapis ustawień, brak zapisu przy przełączaniu, zmiana nazwy ulika, brak ołówków; Elm + E2E. `comprehensive-test-scenarios` może wymagać dopisania scenariuszy per widok.
- **Zachowanie szkicu:** decyzja 5A (szkic w pamięci między zakładkami) wymaga jasnego resetu przy ponownym otwarciu widoku i przy „Anuluj”; testować oba przypadki.
- **Etykieta „Zbor”/„Harvest”:** placeholder; jeśli produktywnie zaplanowano inną nazwę, wystarczy zmiana i18n bez zmian logiki.
- **Zgodność z `ui-ux-apiary-list`:** ten spec opisuje stan obecny (ołówki) jako analizę i sugestie popraw; nowa zmiana zastępuje ołówki zakładkami, nie zmienia wymagań responsywności/cele dotykowe. Po wdrożeniu warto zaktualizować sekcję „Stan obecny” w `ui-ux-apiary-list` (edytura opisowa, poza zakresem tej zmiany).

## Strategia weryfikacji

- `make elm_test` dla logiki przełączania/zakładek i ewentualnych czystych funkcji walidacji (jeśli wyodrębnionych).
- `make e2e_test` dla przepływów: otwarcie pasieki towarowej, zakładki, ustawienia/zapis, placeholder „Zbor”, brak ołówka; otwarcie trutowiska, zakładki, ustawienia/nazwa/NFC, zmiana nazwy ulika, brak ołówka.
- `make test_openspec` dla walidacji specyfikacji; `make all_test` po implementacji.
- Sprawdzenie, że przełączenie zakładek nie generuje zapisów (np. obserwacja/log portów lub test E2E z bazą testową) oraz że dane i istniejące podwidoki pozostają nietknięte.