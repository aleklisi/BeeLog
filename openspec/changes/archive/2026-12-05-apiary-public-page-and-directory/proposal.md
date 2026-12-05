# Proposal: Publiczny profil pszczelarza (`/{slug}`) oraz katalog „Nasze pasieki”

## Why
Pszczelarze korzystający z BeeLog chcą mieć prostą publiczną wizytówkę swojej pasieki pod stałym, czytelnym adresem (do podpięcia pod tag NFC i kod QR) oraz możliwość dobrowolnej prezentacji swojej pasieki na publicznej liście „Nasze pasieki” — bez konieczności logowania przez odwiedzających. Wizytówka ma prezentować pszczelarza/gospodarstwo i jego pasiekę, a nie pojedyncze pasieczysko, ponieważ jeden użytkownik może prowadzić wiele pasieczysk.

## What Changes
- Dodanie publicznego profilu pszczelarza w kolekcji `publicProfiles/{slug}` (identyfikator dokumentu = slug), dostępnego bez logowania pod adresem `/{slug}`.
- Dodanie publicznego katalogu „Nasze pasieki” pod adresem `/nasze-pasieki` z listą profili; bez mapy, Leaflet i geokodowania.
- Dodanie routingu opartego na ścieżce (`pathname`) obok istniejących tras hash (`#hive/...`, `#ulik/...`, `#breeding-frame/...`), które pozostają bez zmian dla wewnętrznych deep-linków.
- Dodanie zwijanej sekcji „Publiczny profil pszczelarza” w Ustawieniach, niezależnej od sekcji Ogólne, Pasieczyska towarowe i Trutowiska: slug z krótkim wyjaśnieniem, nazwa, opis w Markdown, zdjęcie, adres tekstowy, opcjonalny telefon oraz pole „opublikuj mój profil”; bez pól szerokości i długości geograficznej.
- Renderowanie Markdown wyłącznie z whitelistowanej podzbioru składni, po stronie klienta, bez surowego HTML i z sanityzacją.
- Kompresja zdjęcia po stronie klienta do rozmiaru mieszczącego się w dokumencie Firestore (bez Cloud Storage).
- Reguły bezpieczeństwa Firestore: publiczny odczyt wyłącznie opublikowanych profili, zapis wyłącznie właściciela, brak przechowywania adresu e-mail.
- Zachowanie spójności z architekturą BeeLog (Elm MVU, Vite, Firebase Hosting, tryb jasny i ciemny `dark:`, i18n PL/EN, testy `make test_openspec`, `make elm_test`, `make e2e_test`).

## Decisions
1. **Jeden profil na użytkownika, nie na pasieczysko.** Profil reprezentuje pszczelarza/gospodarstwo i jest wspólny dla wszystkich jego pasieczysk. Kolekcja: `publicProfiles/{slug}`, gdzie identyfikator dokumentu jest jednocześnie publicznym slugiem. Wskaźnik `users/{uid}.publicProfileSlug` przechowuje aktualny slug użytkownika i jest aktualizowany transakcyjnie przy tworzeniu oraz zmianie profilu, co pozwala wykryć próbę utworzenia drugiego profilu.
2. **Pola dokumentu:** `slug` (string, równy id dokumentu), `displayName` (string), `descriptionMarkdown` (string), `photoDataUrl` (string, opcjonalny), `addressText` (string, opcjonalny), `phone` (string, opcjonalny), `published` (boolean), `updatedAt` (Timestamp). Adres e-mail i `ownerUid` nie są przechowywane w publicznym dokumencie. *(Pole `location` zostało usunięte decyzją 17.)*
3. **Slug:** definiowany przez użytkownika; dozwolone małe litery `a-z`, cyfry `0-9` i myślnik `-`; długość 3–40 znaków; brak myślnika na początku/końcu i brak dwóch myślników pod rząd. Unikalność globalna wynika z identyfikatora dokumentu. Lista zarezerwowanych slugów: `nasze-pasieki`, `q`, `settings`, `api`, `login`, `assets`, `static`, `index` (oraz istniejące ścieżki aplikacji). Zmiana sluga tworzy nowy dokument i usuwa stary; stary adres przestaje działać bez przekierowania, a UI ostrzega o utracie dotychczasowego linku/NFC/QR.
4. **Routing publiczny:** nowy, mały router ścieżek w JS (`frontend/src/index.js`) odczytuje `window.location.pathname` przy starcie i nasłuchuje `popstate`, przekazując ścieżkę do Elma przez port. Trasy `/{slug}` i `/nasze-pasieki` są obsługiwane po stronie publicznej; istniejące trasy hash pozostają w użyciu dla deep-linków do uli, ulików i ramek hodowlanych. Znane ścieżki aplikacji i slugi zarezerwowane nigdy nie są interpretowane jako profil.
5. **Hosting:** Firebase Hosting już przekierowuje wszystkie ścieżki do `index.html` (`rewrites: ** -> /index.html`), więc route path-based nie wymaga zmian w konfiguracji hostingu poza ewentualnym cache/headers.
6. **Reguły dostępu:** publiczny odczyt `publicProfiles/{slug}` tylko gdy `published == true`; właściciel wskazany przez prywatne `users/{uid}.publicProfileSlug` może czytać i zapisywać własny dokument także gdy jest nieopublikowany. Reguły odrzucają zapis bez odpowiadającego mu wskaźnika i uniemożliwiają wskazanie cudzego profilu. Brak możliwości odczytu nieopublikowanych profili przez osoby postronne. Katalog odpytuje wyłącznie `published == true`, sortuje po `updatedAt` malejąco i pobiera maksymalnie 100 profili.
7. **Katalog „Nasze pasieki”:** lista profili bez mapy. *(Pierwotny wariant lista + mapa z Leaflet/OpenStreetMap i markerami z `location` został zastąpiony decyzją 17.)*
8. **Markdown:** renderowany po stronie klienta z whitelistowanego podzbioru (nagłówki, akapity, pogrubienie/kursywa, listy, linki, cytaty, kod inline). Surowy HTML jest traktowany jako tekst lub usuwany. Renderer działa przez port JS (np. `marked` + `DOMPurify` lub równoważny, sanityzowany renderer); linki otrzymują `rel="noopener noreferrer"` i `target="_blank"`.
9. **Zdjęcie:** przetwarzane w przeglądarce przez canvas do maksymalnie 1200 px dłuższego boku, JPEG/WebP z jakością ~0,8, a wynik zapisany jako data URL. Plik lub wynik przekraczający ~400 KB jest odrzucany z czytelnym komunikatem. Brak Cloud Storage i brak uploadu plików.
10. **Publikacja:** profil jest domyślnie nieopublikowany. Użytkownik widzi podgląd przed publikacją, a checkbox „Opublikuj mój profil” jest jawną zgodą. Odznaczenie publikuje natychmiastowe ukrycie profilu w katalogu i pod `/{slug}` (404/komunikat o braku profilu). Publikacja wymaga `displayName` i poprawnego sluga; pozostałe pola są opcjonalne.
11. **Ustawienia:** sekcja profilu publicznego w Ustawieniach zawiera wszystkie pola, walidację inline, licznik znaków opisu, podgląd, przycisk kopiowania linku oraz informację o NFC/QR. Interfejs jest w PL/EN, obsługuje `dark:` i duże cele dotykowe. *(Zwijana sekcja, wyjaśnienie sluga i usunięcie pól lokalizacji: decyzje 16–18.)*
12. **Usuwanie konta:** usunięcie konta usuwa także dokument `publicProfiles/{slug}` (best effort). Jest to zależność międzychange’owa z `self-service-account-deletion`; do czasu jej wdrożenia usunięcie profilu musi być możliwe ręcznie z Ustawień.
13. **Prywatność:** publiczny profil nie zawiera e-maila, identyfikatora użytkownika ani danych innych pasieczysk.
14. **Testy:** testy jednostkowe walidacji sluga i sanityzacji Markdown, testy reguł Firestore dla odczytu publicznego/nieopublikowanego/zapisu obcego użytkownika oraz testy E2E publicznego profilu, katalogu, zwijanej sekcji ustawień i cofnięcia publikacji; bez testów mapy. *(Zakres bez mapy potwierdzony decyzją 17.)*
15. **Prywatne mapowanie właściciela (Grill me, 2026-12-05; zastępuje wcześniejsze wzmianki o `ownerUid` w decyzjach 2, 6 i 13):** dokument `publicProfiles/{slug}` nie zawiera `ownerUid`, ponieważ publiczny odczyt Firestore ujawnia wszystkie pola dokumentu. Właścicielstwo wynika wyłącznie z chronionego dokumentu `users/{uid}.publicProfileSlug`; tworzenie, zmiana sluga i usunięcie profilu aktualizują wskaźnik i dokument(y) profilu atomowo.
16. **Zwijana sekcja profilu publicznego (Grill me, 2026-12-05):** ustawienia profilu publicznego są opakowane w piątą, niezależnie zwijaną sekcję Ustawień, renderowaną jako pierwsza — przed sekcją Ogólne. Sekcja jest domyślnie rozwinięta, ma własny przycisk z `aria-expanded` i `data-testid="settings-section-toggle-public-profile"`, a jej treść ma `data-testid="settings-section-public-profile"`. Toggle nie wpływa na stan pozostałych sekcji.
17. **Bez lokalizacji i mapy (Grill me, 2026-12-05; zastępuje lokalizację w decyzjach 2, 7, 11 i 14):** publiczny profil nie przechowuje współrzędnych geograficznych, a katalog „Nasze pasieki” nie wyświetla mapy. Usuwamy pola „Szerokość geograficzna” i „Długość geograficzna”, pole `location` z modelu i dokumentu, zależność Leaflet/OpenStreetMap, markery oraz testy mapy. Adres jest prezentowany wyłącznie jako `addressText`.
18. **Wyjaśnienie sluga (Grill me, 2026-12-05):** pod polem slug wyświetlany jest krótki tekst pomocniczy w PL/EN wyjaśniający, że slug to końcowa część publicznego adresu profilu (np. `pasieka-lisiecka` w `https://<host>/pasieka-lisiecka`) oraz że dozwolone są małe litery, cyfry i myślniki o długości 3–40 znaków.

## Capabilities

### New Capabilities
- `apiary-public-page-and-directory`: public beekeeper profiles and the directory of published profiles.

### Modified Capabilities
- `settings-and-user`: Ustawienia zyskują piątą, niezależnie zwijaną sekcję „Publiczny profil pszczelarza”, domyślnie rozwiniętą jak pozostałe sekcje.

## Impact
- Affected specs: `apiary-public-page-and-directory`, `settings-and-user`
- Affected code: `frontend/src/index.js` (router ścieżek, porty, renderer Markdown, kompresja zdjęcia; usunięcie Leaflet i mapy), `frontend/src/Main.elm` (flagi, model i widoki publiczne; usunięcie pól lokalizacji), `frontend/src/Views/Settings.elm` (zwijana sekcja profilu publicznego, wyjaśnienie sluga, usunięcie pól szerokości/długości), `frontend/src/PublicProfile.elm` (usunięcie dekodowania `location`), `frontend/src/Types/Core.elm`, nowe widoki publiczne w `frontend/src/Views/`, `src/firebase.js` (odczyt/zapis `publicProfiles`), `firestore.rules`, `firestore.indexes.json` (indeks `published` + `updatedAt`), `package.json` (usunięcie Leaflet, renderer Markdown/sanityzator), style `dark:`, testy `make test_openspec`, `make elm_test`, `make e2e_test`.
- Poza zakresem: Cloud Storage, Cloud Functions, geokodowanie adresów, mapa katalogu, lokalizacja geograficzna profilu, wiele zdjęć, galerie, edytor WYSIWYG, osobny profil per pasieczysko.

## Pytania i odpowiedzi

1. **Czy profil ma pokazywać liczbę pasieczysk lub linki do publicznych pasieczysk?** Na razie nie — profil jest wizytówką pszczelarza. Jeśli w przyszłości ma linkować do pasieczysk, potrzebny będzie publiczny identyfikator pasieczyska i osobna decyzja o ujawnianiu lokalizacji.
2. **Czy dopuścić wiele zdjęć lub galerię?** Poza zakresem tej zmiany; model przewiduje jedno zdjęcie.
3. **Czy dodać przycisk „Zgłoś profil” w katalogu?** Nie w tej zmianie; brak backendu moderacji. Ewentualnie później przez link `mailto:` do administratora.
4. **Czy mapa ma klastrować markery przy >100 profilach?** Nie dotyczy — mapa została usunięta decyzją 17. Katalog pozostaje listą do 100 profili.
5. **Czy telefon ma być klikalny (`tel:`)?** Decyzja UI: tak, ale tylko gdy podany; wymaga uwzględnienia w sanityzacji i i18n.
6. **Czy profil ma być indeksowany przez wyszukiwarki?** Domyślnie tak dla opublikowanych; trzeba potwierdzić, czy dodać `robots`/`sitemap`. To decyzja operacyjna, nie blokuje implementacji.
7. **Co z lokalizacją i mapą po usunięciu pól współrzędnych?** Usuwamy je w całości: profil nie przechowuje `location`, a katalog nie wyświetla mapy ani markerów; adres pozostaje tekstem. Decyzja potwierdzona przez właściciela 2026-12-05.

Rozstrzygnięcia: profil nie pokazuje liczby ani listy pasieczysk; pozostaje przy jednym zdjęciu i bez zgłoszeń moderacyjnych. Telefon jest klikalny (`tel:`) tylko wtedy, gdy podano numer. Opublikowane profile są publicznie indeksowalne; dedykowane `robots` i `sitemap` nie wchodzą do MVP. Lokalizacja geograficzna i mapa katalogu są poza zakresem.
