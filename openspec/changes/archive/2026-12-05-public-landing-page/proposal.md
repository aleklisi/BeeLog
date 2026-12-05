# Proposal: Publiczna strona startowa przed logowaniem

## Why

Obecnie pierwszy ekran niezalogowanego użytkownika to wyłącznie karta logowania. Nie wyjaśnia ona, czym jest BeeLog, jakie funkcje oferuje, ani nie prowadzi do publicznego katalogu pasiek. Osoba, która trafia na aplikację bez konta, nie ma prostego wejścia do treści „O projekcie” i „Nasze pasieki”, a logowanie jest jedyną dostępną akcją.

## What Changes

- Dodanie publicznej strony startowej pod `/` dla użytkowników niezalogowanych.
- Górny pasek publiczny: nazwa BeeLog po lewej, zakładki „O projekcie” i „Nasze pasieki” oraz przycisk „Zaloguj się” w prawym górnym rogu.
- Domyślna zakładka „O projekcie”: krótki opis projektu i lista dostępnych funkcjonalności w języku polskim i angielskim.
- Zakładka „Nasze pasieki” pod `/nasze-pasieki`: dotychczasowy publiczny katalog profili (lista + mapa) osadzony w tym samym publicznym układzie.
- Przeniesienie logowania pod `/login` i połączenie go z przyciskiem „Zaloguj się”; dotychczasowy ekran logowania z przyciskiem Google i linkiem do polityki prywatności pozostaje bez zmian funkcjonalnych.
- Rozszerzenie routingu ścieżek o `/` i `/login`; trasy `/{slug}` oraz istniejące deep-linki hash pozostają bez zmian.
- Ujednolicenie nagłówka publicznego dla landingu, katalogu i profili publicznych: brand, zakładki i przycisk logowania.
- Synchronizacja adresu po wylogowaniu: użytkownik trafia na `/login`.
- Zachowanie obsługi języka PL/EN, trybu ciemnego, responsywności od 360 px i dostępności klawiaturowej.
- Brak zmian w Cloud Firestore, regułach bezpieczeństwa, indeksach i danych; katalog nadal odczytuje wyłącznie opublikowane profile.

## Decisions

1. **Trzy trasy publiczne:** `/` — landing z zakładką „O projekcie”, `/nasze-pasieki` — landing z aktywną zakładką „Nasze pasieki”, `/login` — dotychczasowy ekran logowania. Nawigacja korzysta z istniejącego routera `pathname` i `history.pushState` (`frontend/src/index.js`), więc działa przycisk wstecz/dalej i bezpośrednie wejście.
2. **Domyślny widok:** wejście na `/` pokazuje „O projekcie”. Wejście na `/nasze-pasieki` pokazuje katalog z aktywną zakładką „Nasze pasieki”.
3. **Wspólny publiczny nagłówek:** na `/`, `/nasze-pasieki` i `/{slug}` wyświetla brand po lewej, zakładki na środku i przycisk „Zaloguj się” po prawej. Na `/login` nagłówek pokazuje brand oraz link powrotu do landingu, bez przycisku logowania.
4. **Przycisk logowania jako link do `/login`,** a nie modal ani bezpośredni popup Google. Dzięki temu adres jest udostępnialny i działa historia przeglądarki; faktyczne logowanie Google pozostaje na ekranie `/login`.
5. **Katalog bez duplikacji:** zakładka „Nasze pasieki” renderuje istniejący `publicDirectoryView` z listą, mapą, limitem 100 profili, stanem pustym i obsługą błędów. Nie powstaje drugie zapytanie ani druga implementacja listy.
6. **Treść statyczna w Elm:** opis projektu i funkcjonalności jest dwujęzycznym tekstem w kodzie widoku (wzorzec stosowany już przez widoki publiczne), bez CMS i bez nowych dokumentów Firestore. Treść wymienia wyłącznie funkcje dostępne, a funkcje planowane są pominięte.
7. **Zalogowani bez zmian:** użytkownik zalogowany na `/` nadal widzi główny widok aplikacji. Publiczne trasy pozostają dla niego dostępne tak jak dziś.
8. **Wylogowanie:** czyści stan aplikacji, ustawia widok logowania i synchronizuje adres na `/login`.
9. **Dostępność i responsywność:** zakładki są linkami w elemencie `nav` z `aria-current="page"` dla aktywnej pozycji; przycisk logowania ma cel dotykowy co najmniej 44 px i widoczny fokus; pasek zawija się na wąskich ekranach bez poziomego przewijania; wszystkie nowe style mają warianty `dark:`.
10. **Bez zmian danych i kosztów:** landing nie wykonuje żadnych odczytów Firestore. Katalog wykonuje dotychczasowe zapytanie po `published == true` z limitem 100.
11. **Testy:** aktualizacja istniejącego testu pierwszego ekranu (logowanie wymaga kliknięcia „Zaloguj się”), nowe testy E2E landingu, zakładek, trasy `/login`, historii przeglądarki, języka EN, trybu ciemnego oraz układu mobilnego i desktopowego. Testy katalogu i profili publicznych pozostają zielone.
12. **Poza zakresem:** SSR/SEO, CMS do edycji treści, nowe kolekcje Firestore, zmiany reguł bezpieczeństwa, płatności i rejestracja innymi metodami niż Google.

## Capabilities

### New Capabilities

- `public-landing-page`: publiczny landing przed logowaniem z zakładkami „O projekcie” i „Nasze pasieki”, wspólnym nagłówkiem, przyciskiem logowania i trasą `/login`.

### Modified Capabilities

- None.

## Impact

- Affected specs: `public-landing-page`.
- Affected code: `frontend/src/Main.elm` (nowy `ViewState`, routing `/` i `/login`, publiczny nagłówek, widok „O projekcie”, obsługa wylogowania), `frontend/src/index.js` (obsługa ścieżki `/login` i istniejącego routera), opcjonalnie `frontend/src/Views/` dla wydzielonego widoku landingu, `frontend/src/styles.css` (style paska publicznego, jeśli nie wystarczą klasy Tailwind).
- Zależność: korzysta z publicznego katalogu i profili z nieukończonej zmiany `apiary-public-page-and-directory`; nie zmienia jej modelu danych ani reguł.
- Testy: `e2e/login-and-settings.spec.js` (nowy pierwszy ekran), nowy `e2e/public-landing.spec.js`, istniejące `e2e/public-profiles.spec.js`.
- Poza zakresem: Cloud Firestore, `firestore.rules`, `firestore.indexes.json`, Firebase Auth, Cloud Functions, tłumaczenia zarządzane zewnętrznie.
