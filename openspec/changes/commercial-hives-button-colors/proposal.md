# Change: Ujednolicenie kolorów przycisków w widoku pasieczysk i uli towarowych

## Why
W widokach pasieczysk, list uli i szczegółów ula towarowego akcje o różnej roli bywają stylizowane niespójnie, a część z nich nadal korzysta z lokalnych, przypadkowych kolorów. Użytkownik w terenie musi szybko rozróżnić akcję główną, destrukcyjną, anulowanie, obsługę NFC, dyktowanie i zmianę kolejności — w trybie jasnym i ciemnym. Spójne role kolorystyczne zmniejszają ryzyko pomyłki, zwłaszcza przy usuwaniu i anulowaniu.

## What Changes
- Weryfikacja i domknięcie istniejących ról kolorystycznych w widokach pasieczysk i uli towarowych; bez wprowadzania nowej palety.
- Akcje tworzenia, zmiany nazwy, zapisu i nawigacji/powrotu: ciemnozielona rola główna.
- Usuwanie ula lub pasieczyska: czerwona rola destrukcyjna.
- Anulowanie zmian: rola drugorzędna/neutralna — **nie czerwona**. Poprzednia propozycja błędnie przypisywała anulowaniu kolor czerwony; ta zmiana to koryguje.
- NFC: niebieska rola; dyktowanie notatek: brązowa rola.
- Zmiana kolejności / przeciąganie: neutralna powierzchnia z widocznym uchwytem/ikoną i pierścieniem fokusu, nie tylko kolor.
- Stany nieaktywne i ładowania: obniżona widoczność przy zachowaniu czytelności i `aria-disabled`.
- Zachowanie spójności z BeeLog (Elm MVU, Tailwind `dark:`, i18n, testy `make elm_test`, `make e2e_test`).

## Decisions

### Brak nowej palety
- Nie wprowadzamy nowych ról ani kolorów. Korzystamy z istniejących ról `Ui.Components.ButtonRole`: `Primary`, `Save`, `Secondary`, `Neutral`, `Destructive`, `Nfc`, `Voice` i istniejących klas `ui-btn-*`.
- Wzorce są już opisane w specyfikacjach głównych: `apiary-views` (tworzenie/zmiana nazwy/nawigacja/pasieczyska), `hives` (akcje główne, destrukcyjne, anulowanie, dyktowanie), `nfc-and-data` (NFC), `ui-theme-colors` (kontrast i role), `commercial-hive-ordering` (uchwyt przeciągania) oraz `ui-component-standards` (hierarchia i dostępność).
- Ta zmiana jest zmianą weryfikującą i porządkującą: usuwa lokalne, niespójne style i domyka luki, a nie tworzy nowego systemu kolorów.

### Mapowanie akcji
- **Ciemnozielony (primary/save)**: dodawanie pasieczyska/ula, zmiana nazwy, zapis zmian, powrót i nawigacja między widokami.
- **Czerwony (destructive)**: usunięcie ula, usunięcie pasieczyska, usunięcie korpusu (z zabezpieczeniem minimum jednego korpusu).
- **Drugorzędny/neutralny (secondary/neutral)**: anulowanie zmian, anulowanie potwierdzenia usunięcia, akcje pomocnicze, zamykanie modala. Anulowanie SHALL NOT być czerwone, aby nie myliło się z usunięciem.
- **Niebieski (nfc)**: kopiowanie linku NFC, przypisywanie/odczyt tagu NFC.
- **Brązowy (voice)**: rozpoczęcie i zatrzymanie dyktowania notatek.
- **Neutralny z uchwytem**: przeciąganie kafelka ula lub korpusu; powierzchnia neutralna, widoczny uchwyt `⠿`/ikona, `cursor: grab/grabbing`, pierścień fokusu. Kolor nie jest jedynym nośnikiem informacji o możliwości przeciągania.

### Zakres widoków
- Lista pasieczysk (`ApiaryList`), lista uli w pasieczysku towarowym (`PasieczyskoTowarowe`), szczegóły ula (`HiveDetail`) oraz szczegóły ulika (`UlikDetail`), aby te same role wyglądały tak samo w całym obszarze towarowym.
- Akcje w modalach (potwierdzenie usunięcia, zmiana nazwy, tworzenie) korzystają z tych samych ról co akcje w widoku.
- Nie zmieniamy układu ani hierarchii akcji poza tym, co wynika z poprawy czytelności i dostępności.

### Anulowanie
- Anulowanie jest zawsze akcją drugorzędną/neutralną, umieszczoną obok akcji głównej, ale wizualnie od niej słabszą.
- Anulowanie potwierdzenia usunięcia również jest neutralne; czerwony pozostaje wyłącznie przycisk samego usunięcia.
- Etykieta „Anuluj” MUST być jednoznaczna i nie może być skracana do ikony bez dostępnej nazwy.

### Stany nieaktywne i ładowania
- Przycisk nieaktywny (`disabled`) ma obniżoną intensywność, ale czytelny tekst i widoczną etykietę; nie może wyglądać jak aktywna akcja.
- Dla przycisków sterowanych stanem ładowania stosujemy `aria-disabled="true"` i blokadę ponownego kliknięcia; tekst może się zmienić na „Zapisywanie…”.
- Fokus klawiatury pozostaje widoczny również na przyciskach nieaktywnych, które są tylko wizualnie wyciszone (jeżeli pozostają w porządku fokusu).

### Dostępność i tryb ciemny
- Każda rola ma czytelny kontrast w trybie jasnym i ciemnym (`dark:`) oraz widoczne stany `hover` i `focus-visible`.
- Rola akcji jest rozpoznawalna nie tylko po kolorze: przez etykietę, ikonę, położenie i kształt.
- Obszar aktywacji przycisków wynosi co najmniej 44 px na ekranach dotykowych.
- Uchwyt przeciągania ma dostępną etykietę (np. „Przeciągnij, aby zmienić kolejność”) i jest osiągalny z klawiatury, jeśli widok oferuje alternatywną zmianę kolejności.

### Testy
- Testy jednostkowe/komponentowe: mapowanie ról na klasy, brak czerwonego anulowania, obecność `aria-disabled` i pierścienia fokusu.
- Test E2E: widoczność i rozróżnialność akcji w obu motywach, anulowanie bez usuwania, przeciąganie z uchwytem, stan nieaktywny.

## Impact
- Affected specs: `commercial-hives-button-colors`; istniejące `apiary-views`, `hives`, `nfc-and-data`, `ui-theme-colors`, `commercial-hive-ordering`, `ui-component-standards`.
- Affected code: `Views/ApiaryList.elm`, `Views/PasieczyskoTowarowe.elm`, `Views/HiveDetail.elm`, `Views/UlikDetail.elm`, `Ui/Components.elm` (role i klasy), `styles.css` (jeśli trzeba domknąć styl), `I18n.elm` (etykiety), testy `make elm_test` i `make e2e_test`.
