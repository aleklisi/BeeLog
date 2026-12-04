# Change: Aktualizacja README do obecnego stanu kodu oraz zasada aktualizacji README przy każdym zadaniu realizowanym przez AI

## Why
`README.md` jest pierwszym plikiem, który widzi nowa osoba i agent AI. W miarę rozwoju BeeLog (PWA w Elm MVU + Vite + Firebase) README może opisywać nieistniejące komendy, pomijać nowe funkcje, mieszać funkcje planowane z dostępnymi albo dublować historię z `CHANGELOG.md`. Bez wyraźnej zasady agenci AI kończą zadania bez sprawdzenia README, przez co dokumentacja systematycznie się dezaktualizuje.

Potrzebujemy dwóch rzeczy: jednorazowego doprowadzenia README do zgodności z obecnym kodem oraz trwałej reguły w `AGENTS.md`, że każde zadanie AI weryfikuje README i aktualizuje je, gdy zmieniają się funkcje, konfiguracja, struktura lub komendy — albo jawnie potwierdza, że aktualizacja nie jest potrzebna.

## What Changes
- Przebudowanie `README.md` do zwięzłego, aktualnego przeglądu projektu z sekcjami: przegląd, stos technologiczny, szybki start, konfiguracja środowiska, skrypty i testy, wdrożenie, podsumowanie funkcji, linki do dokumentacji oraz licencja.
- Oparcie treści README na rzeczywistym kodzie i konfiguracji: `Makefile`, `package.json`, `vite.config.mjs`, `src/firebase.js`, `firebase.json` i `openspec/specs/`.
- Dodanie do `AGENTS.md` reguły obowiązkowej weryfikacji i aktualizacji `README.md` przy każdym zadaniu realizowanym przez AI.
- Zdefiniowanie listy zmian „README-worthy” oraz przypadków, w których aktualizacja nie jest potrzebna, ale wymagane jest jawne potwierdzenie.
- Rozdzielenie odpowiedzialności: `README.md` = obecny stan i szybki start, `docs/` = szczegóły, `CHANGELOG.md` = historia, `openspec/specs/` = wymagania.
- Oznaczanie funkcji planowanych jako planowanych, z linkiem do odpowiedniej zmiany OpenSpec, bez sugerowania, że są dostępne.
- Brak zmian w kodzie aplikacji — zmiana dotyczy wyłącznie `README.md`, `AGENTS.md` i plików zmiany OpenSpec.

## Decisions

1. **Rola README:** `README.md` to zwięzły przegląd obecnego stanu projektu i punkt wejścia. Szczegóły architektury, modelu danych, developmentu i funkcji żyją w `docs/`; README linkuje do `docs/README.md` i nie powiela ich treści.
2. **Język i styl:** README pozostaje po polsku, spójny terminologicznie z `docs/` („pasieczysko”, „ulik weselny”, „trutowisko”, „korpus”, „półnadstawka”). Nazwy techniczne, komendy, zmienne i identyfikatory pozostają w oryginalnym brzmieniu.
3. **Wymagane sekcje i kolejność:**
   1. tytuł i jednozdaniowy opis projektu,
   2. „Przegląd” — czym jest BeeLog i dla kogo,
   3. „Stos technologiczny”,
   4. „Szybki start” — `npm install`, `npm run dev`, adres lokalny,
   5. „Konfiguracja środowiska” — zmienne `VITE_FIREBASE_*`, emulatory, tryb E2E,
   6. „Skrypty i testy” — cele `make` i skrypty `npm`,
   7. „Wdrożenie” — build, hosting, `make deploy`,
   8. „Funkcje” — zwięzłe podsumowanie dostępnych funkcji z linkami do `docs/features/`,
   9. „Dokumentacja” — link do `docs/README.md` i najważniejszych dokumentów,
   10. „Licencja” — odesłanie do `LICENSE`.
4. **Zwięzłość:** README nie opisuje każdego pola formularza ani każdego scenariusza. Dla funkcji wystarczy 1–2 zdania lub krótka lista; szczegóły są w `docs/features/`. Docelowo README powinno pozostać dokumentem do szybkiego czytania, a nie podręcznikiem.
5. **Weryfikacja względem kodu:** każda komenda w README musi istnieć w `Makefile` lub `package.json`; każda zmienna środowiskowa musi odpowiadać `src/firebase.js`; każdy opis funkcji musi odpowiadać kodowi i `openspec/specs/`. Opis wdrożenia musi być zgodny z `firebase.json` i workflowami CI.
6. **Funkcje dostępne vs planowane:** README ma osobną, wyraźnie oznaczoną sekcję lub podsekcję „Planowane funkcje”, zawierającą wyłącznie funkcje niezaimplementowane, z linkiem do zmiany OpenSpec. Funkcje planowane nie mogą być prezentowane jako dostępne.
7. **README a CHANGELOG:** README opisuje stan obecny, `CHANGELOG.md` historię. README nie zawiera listy „co nowego” ani wpisów changeloga; może linkować do `CHANGELOG.md`.
8. **README a docs i OpenSpec:** README nie kopiuje wymagań ani szczegółowej dokumentacji. Linkuje do `docs/README.md` oraz do `openspec/specs/` jako źródła wymagań.
9. **Reguła w AGENTS.md:** każde zadanie realizowane przez AI musi na końcu zweryfikować `README.md`. Jeżeli zmiana dotyczy funkcji, konfiguracji, struktury, komendy, zmiennej środowiskowej lub kroku wdrożenia — README musi zostać zaktualizowane w tym samym zadaniu. Jeżeli nie — agent musi jawnie napisać, że sprawdził README i aktualizacja nie jest potrzebna.
10. **Lista zmian README-worthy:** nowa lub zmieniona funkcja widoczna dla użytkownika; nowy/usunięty/zmieniony cel `make` lub skrypt `npm`; nowa/zmieniona zmienna środowiskowa lub port; zmiana kroku wdrożenia lub konfiguracji Firebase; zmiana struktury katalogów istotna dla architektury; zmiana wymagań wstępnych; zmiana licencji. Zmiany wewnętrzne (refaktor bez wpływu na zachowanie, testy jednostkowe, poprawki stylu) zwykle nie wymagają aktualizacji README, ale wymagają jawnego potwierdzenia.
11. **Brak sekretów:** README nie zawiera kluczy prywatnych, tokenów ani sekretów. Publiczna konfiguracja Firebase (apiKey, projectId itd.) może być opisana jako zmienne środowiskowe, ale README nie jest miejscem na wartości wrażliwe.
12. **Walidacja:** zmiana wymaga `make test_openspec`. Jeżeli istnieje `make docs_check` (zmiana `project-documentation-and-features-guide`), README jest objęte walidacją linków wewnętrznych i należy uruchomić także `make docs_check`.
13. **Koordynacja:** zmiana `project-documentation-and-features-guide` dodaje wyłącznie sekcję „Dokumentacja” z linkiem do `docs/README.md`; ta zmiana wykonuje pełną przebudowę README i ma pierwszeństwo w razie konfliktu.
14. **Zakres:** wyłącznie `README.md`, `AGENTS.md` i pliki zmiany OpenSpec. Bez zmian w kodzie Elm/JS, `firestore.rules`, konfiguracji Firebase/Vite i testach aplikacji.

## Impact
- Affected specs: `readme-sync-and-ai-rule`
- Affected code: `README.md` (pełna aktualizacja i uporządkowanie sekcji), `AGENTS.md` (nowa reguła weryfikacji i aktualizacji README), pliki zmiany OpenSpec (`proposal.md`, `spec.md`, `notes_and_questions.md`).
- Poza zakresem: kod Elm i JavaScript, `firestore.rules`, `firebase.json`, `vite.config.mjs`, testy `make elm_test` i `make e2e_test`, `docs/` (należy do `project-documentation-and-features-guide`), wpis w `CHANGELOG.md` (dodawany przy implementacji zgodnie z regułą repozytorium).
