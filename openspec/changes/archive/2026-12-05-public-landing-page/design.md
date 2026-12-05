# Design: Publiczna strona startowa przed logowaniem

## Context

Zobacz `proposal.md` — Why. Stan obecny, istotny dla implementacji:

- `frontend/src/Main.elm` przechowuje `ViewState` w `frontend/src/Types/Core.elm`. Dla niezalogowanych obsługiwane są `LoginView`, `PublicDirectoryView` i `PublicProfileView`; każda inna wartość w gałęzi `LoggedOut` renderuje `loginView`.
- Routing ścieżek jest dwukierunkowy: `frontend/src/index.js` przekazuje `window.location.pathname` w `Flags.initialPath`, nasłuchuje `popstate` i przechwytuje linki `a[data-public-path]`. Elm wystawia port `jsNavigatePublicPath`, który robi `pushState` i odsyła nową ścieżkę przez `pathChanged`.
- `normalizePath` w `Main.elm` usuwa końcowy ukośnik. Trasy `/nasze-pasieki` i `/{slug}` są już rozpoznawane w `init` oraz w `PathChanged`; `/{slug}` korzysta z `PublicProfile.validSlug`, a `login` jest już slugiem zarezerwowanym.
- Publiczny katalog (`publicDirectoryView`) zawiera listę, mapę Leaflet, limit 100, stany ładowania, pusty i błędu. Profile publiczne mają osobną trasę i link powrotny do `/nasze-pasieki`.
- Wspólny `headerView` renderuje się nad każdym widokiem. Dla `LoggedOut` pokazuje dziś wyłącznie nagłówek „BeeLog 🐝”.
- Istniejące testy E2E zakładają, że `/` dla niezalogowanego od razu pokazuje przycisk Google (`e2e/login-and-settings.spec.js`) oraz że po wylogowaniu ten przycisk jest widoczny (`e2e/apiary-lists.spec.js`).

## Goals / Non-Goals

**Goals:**

- Jeden publiczny układ (brand, zakładki, logowanie) współdzielony przez `/`, `/nasze-pasieki` i profile publiczne.
- Rozdzielenie tras: landing `/`, katalog `/nasze-pasieki`, logowanie `/login`.
- Zachowanie historii przeglądarki, bezpośrednich linków i istniejących deep-linków hash.
- Ponowne użycie katalogu i ekranu logowania bez duplikowania logiki Firestore.
- Zachowanie PL/EN, trybu ciemnego, dostępności i responsywności.

**Non-Goals:**

- SSR, prerendering i optymalizacja SEO.
- CMS lub edycja treści landingu z Firestore.
- Nowe kolekcje, reguły bezpieczeństwa, indeksy i zapytania.
- Zmiana wyglądu i logiki formularza logowania Google.
- Rejestracja innymi metodami niż Google.

## Decisions

1. **Trzy trasy publiczne z jednym resolverem.** Nowy moduł `frontend/src/PublicRoutes.elm` eksportuje `normalizePath : String -> String` oraz `resolve : String -> Maybe ViewState`. Reguły: `/` → `PublicLandingView`, `/login` → `LoginView`, `/nasze-pasieki` → `PublicDirectoryView`, poprawny `/{slug}` → `PublicProfileView slug`, pozostałe ścieżki → `Nothing`. `init` i `PathChanged` używają tego samego resolvera, a `Nothing` oznacza fallback do `PublicLandingView` dla niezalogowanych. Alternatywa: duplikować warunki w `init` i `update` — odrzucona, bo łatwo o rozjazd tras; alternatywa: pełny router z biblioteką — odrzucona jako nadmiar dla trzech tras.

2. **Nowy stan `PublicLandingView` w `ViewState`.** Dzięki temu landing jest adresowalny i odróżnialny od `LoginView`. W gałęzi `LoggedIn` `PublicLandingView` mapuje się na `apiariesView`, tak jak obecnie `LoginView`, więc zalogowany użytkownik na `/` nie widzi landingu. `isPublicView` obejmuje nowy stan, aby wylogowanie nie nadpisywało publicznego widoku w sposób sprzeczny z adresem.

3. **Wspólny publiczny nagłówek zamiast osobnego layoutu strony.** W `headerView` gałąź `LoggedOut` deleguje do `publicHeaderView`, który renderuje:
   - brand „BeeLog 🐝” jako link do `/`,
   - `nav` z linkami „O projekcie” (`/`) i „Nasze pasieki” (`/nasze-pasieki`),
   - link-przycisk „Zaloguj się” do `/login` wyrównany do prawej.

   Na `/login` nagłówek pokazuje brand i link powrotu do `/`, bez zakładek i bez przycisku logowania. Linki używają `data-public-path`, więc istniejący JS przechwytuje je bez nowego portu i bez pełnego przeładowania. `aria-current="page"` oznacza aktywną zakładkę; na profilu publicznym aktywna jest „Nasze pasieki”, bo profil jest częścią katalogu. Alternatywa: osobny layout tylko dla landingu — odrzucona, bo prowadziłaby do dwóch nagłówków i niespójności na katalogu/profilu.

4. **Landing jako nowy, czysty widok `frontend/src/Views/Landing.elm`.** Widok przyjmuje `english : Bool`, `darkMode : Bool` i zwraca statyczną treść „O projekcie”. Treść: krótki opis projektu, lista dostępnych funkcji (pasieki i ule, trutowiska, hodowla matek, praca w terenie/NFC, wydajność, publiczne profile, ustawienia i konto) oraz drugorzędne wejście do katalogu. Copy jest dwujęzyczny w kodzie, zgodnie z wzorcem `publicDirectoryView` i `publicProfileView`. Alternatywa: dodać teksty do `I18n.elm` — możliwa później, ale obecne widoki publiczne nie korzystają z `Translations`, a zmiana `I18n` rozszerzyłaby zakres.

5. **Katalog pozostaje bez zmian funkcjonalnych.** Zakładka „Nasze pasieki” nie tworzy nowego widoku listy — `PublicDirectoryView` jest renderowany pod `/nasze-pasieki` jak dziś, tylko z nowym publicznym nagłówkiem. Zapytanie, limit 100, mapa, sortowanie i stany pozostają bez zmian. Zaleta: brak ryzyka regresji i brak podwójnych odczytów. Wada: katalog nadal ma własny nagłówek `h1`, więc etykieta „Nasze pasieki” występuje też jako zakładka — testy powinny rozróżniać je po roli i `data-testid`.

6. **Logowanie przez trasę `/login`, nie przez modal.** Przycisk w nagłówku to link do `/login`. Ekran logowania pozostaje dotychczasowym `loginView` (Google + polityka prywatności) z dodanym linkiem powrotu do landingu. Dzięki trasie działa bezpośredni link, odświeżenie i przycisk wstecz. Alternatywa: pokazywać `loginView` bez zmiany adresu — odrzucona, bo wstecz/dalej i udostępnianie linku byłyby niespójne.

7. **Wylogowanie synchronizuje adres.** `ClickLogout` ustawia `LoggedOut` i `LoginView` oraz wysyła `jsNavigatePublicPath "/login"`. Zachowuje to dotychczasowe oczekiwanie, że po wylogowaniu widać przycisk Google, i usuwa możliwość pozostania na adresie `/nasze-pasieki` czy `/{slug}` przy widoku logowania. `pathChanged` obsłuży `/login` jako `LoginView`, więc stan jest idempotentny.

8. **Rozpoznawanie zalogowania bez nowych zapytań.** Landing nie wywołuje żadnego portu odczytu. `init` ładuje katalog lub profil tylko wtedy, gdy resolver wskaże odpowiednią trasę. `PublicDirectoryView` nadal wywołuje `jsLoadPublicDirectory` w `init` i `PathChanged`, więc liczba odczytów się nie zmienia.

9. **Dostępność i responsywność przez istniejące klasy Tailwind.** Pasek używa `flex flex-wrap`, `gap`, `min-h-11` i `focus-visible` (lub istniejących klas fokusu). Na 360 px brand i logowanie zajmują pierwszy wiersz, zakładki zawijają się do drugiego; nie ma sztywnej szerokości. Zakładki to linki, nie przyciski, bo zmieniają adres. Tryb ciemny: warianty `dark:` i `darkMode` przekazany do widoku landingu dla ewentualnych stylów inline.

10. **Testy bez nowych frameworków.** Route resolver jest czystą funkcją, więc dostaje testy jednostkowe `frontend/tests/PublicRoutesTest.elm`. Przepływy UI pokrywa nowy `e2e/public-landing.spec.js`, a istniejące testy logowania i katalogu są aktualizowane tylko tam, gdzie zmienił się pierwszy ekran lub adres. Testy mobilny/desktopowy mierzą `scrollWidth <= clientWidth` i widoczność akcji, zgodnie z `ui-responsive-layout`.

## Risks / Trade-offs

- **Zmiana pierwszego ekranu łamie istniejące testy E2E** (`page.goto('/')` oczekuje Google) → W zadaniach jawnie zaktualizować `e2e/login-and-settings.spec.js`; test wylogowania pozostawić, bo logout nadal prowadzi do logowania.
- **Niespójny adres po wylogowaniu lub nawigacji wstecz** → Wylogowanie wysyła `jsNavigatePublicPath "/login"`, a wszystkie publiczne linki korzystają z `data-public-path`; test historii obejmuje landing ↔ katalog ↔ logowanie.
- **Podwójna etykieta „Nasze pasieki” (zakładka i nagłówek katalogu) utrudnia selektory testowe** → Zakładki dostają `data-testid="public-tab-about"` i `public-tab-directory`, a testy wybierają po `data-testid` lub roli `navigation`, nie po samym tekście.
- **Fallback nieznanych ścieżek zmienia zachowanie** (wcześniej logowanie, teraz landing) → Świadoma decyzja: nieznany adres nie powinien wyglądać jak ekran logowania. Profil o poprawnym, ale nieistniejącym slugu nadal pokazuje „Nie znaleziono profilu”.
- **Zakładka katalogu może wyglądać na nową funkcję, choć tylko przenosi istniejącą** → Copy landingu i testy odwołują się do istniejącego katalogu; brak nowych odczytów i zmian modelu danych.
- **Landing statyczny nie jest indeksowany przez wyszukiwarki tak dobrze jak SSR** → Poza zakresem; aplikacja pozostaje SPA. Jeśli SEO stanie się wymagane, potrzebna osobna zmiana (prerender/SSR).
- **Rozszerzenie `ViewState` wymaga obsługi we wszystkich miejscach `case`** → Kompilator Elma wymusi wyczerpujące dopasowanie; zadania obejmują `view`, `isPublicView`, `init`, `PathChanged` i testy.

## Migration Plan

- Zmiana wyłącznie frontendowa; brak migracji danych i brak zmian w Firebase.
- Wdrożenie: standardowe `make build` i hosting Firebase. Stare adresy `/{slug}` i `/nasze-pasieki` działają dalej.
- Rollback: przywrócenie poprzedniej wersji frontendu; brak danych do cofania.

## Open Questions

Brak. Decyzje produktowe (trasy, domyślna zakładka, statyczna treść, ponowne użycie katalogu) są zapisane w `proposal.md` i `notes_and_questions.md`.
