# Change: Wybór metody wychowu matek w ustawieniach

## Why
Dotychczas w aplikacji zakładana jest jedna metoda wychowu (**Starter – Finisher**), wymagająca zarówno startera, jak i finishera. W praktyce pszczelarskiej stosuje się również inne metody wychowu — m.in. wychów **w bezmatku** (tylko starter, aż do przeniesienia mateczników do cieplarki) oraz metodę **Doolittle'a / Prata** (tylko finisher). Umożliwienie wyboru metody wychowu w **Ustawieniach** w sekcji **Hodowla matek**, wraz z czytelnym opisem każdej metody w polu `(i)`, pozwoli dopasować proces wychowu do sposobu prowadzenia pasieki.

## What Changes
- Dodanie w **Ustawieniach**, w sekcji **Hodowla matek**, wyboru **metody wychowu** z trzema opcjami:
  1. **Starter – Finisher** (dotychczasowa metoda; wymaga zarówno startera, jak i finishera).
  2. **W bezmatku** (tylko starter, bez finishera — aż do przekładania do cieplarki).
  3. **Doolittle / Prata** (tylko finisher).
- Dodanie ikony/pola informacji `(i)` przy wyborze metody wychowu, wyświetlającego krótki opis dla wybranej metody lub wszystkich dostępnych metod.
- Uwzględnienie wybranej metody wychowu w logice zasobów/planowania serii matek (np. które zasoby są wymagane/aktywne przy danej metodzie) oraz zapisywanie preferencji w ustawieniach użytkownika (Firestore / stan Elm).

## Impact
- Affected specs: `queen-rearing-methods` (oraz powiązania z `queen-rearing-resources` / ustawieniami aplikacji)
- Affected code: frontend Elm (widok ustawień -> sekcja hodowli matek, model metody wychowu, komponent opisu `(i)`, logika walidacji/zasobów serii matek, persystencja ustawień w Firestore, testy `make test_openspec` / `make elm_test` / `make e2e_test`).
