# Notatki i pytania — publiczny profil pszczelarza i katalog „Nasze pasieki”

## Decyzje (potwierdzone)

- **Jeden profil na użytkownika, nie na pasieczysko.** Kolekcja `publicProfiles/{slug}`; id dokumentu = slug; pole `slug` musi być równe id.
- **Pola publiczne:** `slug`, `displayName`, `descriptionMarkdown`, `photoDataUrl`, `addressText`, `phone`, `published`, `updatedAt`. Bez `ownerUid`, adresu e-mail i `location`. *(Pole `location` usunięte decyzją z 2026-12-05 — patrz „Bez lokalizacji i mapy”.)*
- **Mapowanie prywatne (Grill me):** `users/{uid}.publicProfileSlug` jest jedynym wskaźnikiem własności; reguły Firestore używają go do autoryzacji. Użytkownik potwierdził rozdzielenie mapowania 2026-12-05, aby publiczny odczyt nie ujawniał UID.
- **Slug:** 3–40 znaków, `a-z0-9-`, bez myślnika na brzegach i bez `--`; unikalność przez id dokumentu; lista zarezerwowana: `nasze-pasieki`, `q`, `settings`, `api`, `login`, `assets`, `static`, `index` + znane ścieżki aplikacji.
- **Zmiana sluga:** nowy dokument + usunięcie starego, bez przekierowania, z ostrzeżeniem o NFC/QR.
- **Routing:** path-based `/{slug}` i `/nasze-pasieki`; mały router JS czyta `pathname` przy starcie i nasłuchuje `popstate`; istniejące trasy hash pozostają bez zmian.
- **Hosting:** obecny rewrite `** -> /index.html` wystarcza; nie dodajemy przekierowań po stronie hostingu.
- **Reguły:** publiczny odczyt tylko `published == true`; właściciel wskazany prywatnym wskaźnikiem czyta/zapisuje własny dokument także nieopublikowany; brak publicznego listowania nieopublikowanych.
- **Katalog:** zapytanie `published == true`, sortowanie `updatedAt` malejąco, limit 100; lista bez mapy. *(Pierwotny wariant lista + mapa zastąpiony decyzją „Bez lokalizacji i mapy”.)*
- **Mapa (zastąpione):** Leaflet + OpenStreetMap, dynamiczny import tylko na `/nasze-pasieki`, bez klucza API; markery tylko dla profili z `location`; bez geokodowania. *(Usunięte decyzją „Bez lokalizacji i mapy” z 2026-12-05.)*
- **Markdown:** whitelistowany podzbiór, sanityzacja przez port JS (np. `marked` + `DOMPurify`), bez surowego HTML, linki `target="_blank"` + `rel="noopener noreferrer"`.
- **Zdjęcie:** canvas, max 1200 px, JPEG/WebP ~0,8, wynik ≤ ~400 KB jako data URL; brak Cloud Storage.
- **Publikacja:** domyślnie `false`; wymaga nazwy i poprawnego sluga; podgląd przed publikacją; cofnięcie ukrywa natychmiast.
- **Usuwanie konta:** profil usuwany razem z kontem (zależność od `self-service-account-deletion`); do tego czasu ręczne usunięcie/cofnięcie publikacji w Ustawieniach.
- **Prywatność:** brak e-maila, UID i danych innych pasieczysk w publicznym profilu.
- **i18n/motyw:** PL/EN, `dark:`, stany ładowania/błędu/pustki, duże cele dotykowe.
- **Zwijana sekcja profilu publicznego (Grill me, 2026-12-05):** sekcja jest pierwszą zwijaną sekcją Ustawień, domyślnie rozwiniętą, z niezależnym toggle i `aria-expanded`; nie zmienia stanu pozostałych sekcji.
- **Wyjaśnienie sluga (Grill me, 2026-12-05):** pod polem slug wyświetlany jest krótki tekst PL/EN: slug to końcowa część publicznego adresu (np. `pasieka-lisiecka` w `https://<host>/pasieka-lisiecka`), dozwolone małe litery, cyfry i myślniki, długość 3–40 znaków.
- **Bez lokalizacji i mapy (Grill me, 2026-12-05):** usuwamy pola szerokości/długości geograficznej, pole `location`, dekodowanie lokalizacji, Leaflet/OpenStreetMap, mapę katalogu, markery i testy mapy. Adres pozostaje wyłącznie jako `addressText`.

## Rozstrzygnięte pytania

1. **Czy profil ma pokazywać liczbę pasieczysk lub linki do publicznych pasieczysk?** Na razie nie — profil jest wizytówką pszczelarza. Jeśli w przyszłości ma linkować do pasieczysk, potrzebny będzie publiczny identyfikator pasieczyska i osobna decyzja o ujawnianiu lokalizacji.
2. **Czy dopuścić wiele zdjęć lub galerię?** Poza zakresem tej zmiany; model przewiduje jedno zdjęcie.
3. **Czy dodać przycisk „Zgłoś profil” w katalogu?** Nie w tej zmianie; brak backendu moderacji. Ewentualnie później przez link `mailto:` do administratora.
4. **Czy mapa ma klastrować markery przy >100 profilach?** Nie dotyczy — mapa i markery zostały usunięte; katalog jest listą do 100 profili.
5. **Czy telefon ma być klikalny (`tel:`)?** Decyzja UI: tak, ale tylko gdy podany; wymaga uwzględnienia w sanityzacji i i18n.
6. **Czy profil ma być indeksowany przez wyszukiwarki?** Domyślnie tak dla opublikowanych; trzeba potwierdzić, czy dodać `robots`/`sitemap`. To decyzja operacyjna, nie blokuje implementacji.
7. **Co z lokalizacją po usunięciu pól współrzędnych?** Usuwamy lokalizację i mapę w całości; profil nie przechowuje `location`, a katalog prezentuje wyłącznie listę i `addressText`. Decyzja potwierdzona przez właściciela 2026-12-05.

Rozstrzygnięcia: profil nie pokazuje liczby ani listy pasieczysk; pozostaje przy jednym zdjęciu i bez zgłoszeń moderacyjnych. Telefon jest klikalny (`tel:`) tylko wtedy, gdy podano numer. Opublikowane profile są publicznie indeksowalne; dedykowane `robots` i `sitemap` nie wchodzą do MVP. Lokalizacja geograficzna i mapa katalogu są poza zakresem.

## Grill me — przegląd wymagań (2026-12-05)

- **Zachowanie i przepływ:** profil właściciela oraz katalog pozostają oddzielnymi ścieżkami; publikacja jest jawna, cofnięcie publikacji ukrywa profil. Zakres potwierdzony w scenariuszach specyfikacji.
- **Model i Firestore:** publiczny dokument nie przechowuje UID; prywatny wskaźnik w `users/{uid}` jest źródłem własności. Zmiany wskaźnika i profilu muszą być atomowe. Źródła: obecne reguły `firestore.rules` pozwalają wyłącznie właścicielowi czytać `/users/{uid}`; scenariusze profilu w tej specyfikacji.
- **Uprawnienia i bezpieczeństwo:** publiczny odczyt odsłania cały dokument, zatem rozdzielenie UID do prywatnego wskaźnika jest wymagane. Markdown wymaga sanitizacji i URL allowlist. Decyzja właściciela: osobne prywatne mapowanie.
- **Przypadki brzegowe:** nieistniejący i nieopublikowany slug mają ten sam ekran; kolizja sluga nie może nadpisać profilu; błąd transakcji pozostawia poprzedni profil i wskaźnik bez zmian.
- **Offline/PWA/mobile/dark:** publiczne odczyty wymagają sieci; widoki muszą prezentować stan błędu i ponowienia. Responsywność, dotyk i `dark:` są objęte wymaganiami i E2E.
- **Wydajność/koszt:** katalog ma filtr publikacji, porządek `updatedAt` i limit 100; bez mapy, Leaflet i geokodowania.
- **Testy/akceptacja:** testy Elm, reguł i E2E oraz strict OpenSpec są wymagane. Przegląd nie pomija żadnego obszaru.
- **Pozostałe ryzyko nieblokujące:** profile są indeksowalne, ale MVP nie dodaje sitemap ani niestandardowego robots policy (właściciel: produkt; wpływ: wolniejsze odkrywanie URL; status: nieblokujące).

## Grill me — przegląd zmian ustawień (2026-12-05)

- **Zachowanie i przepływ:** ustawienia profilu publicznego są pierwszą, niezależnie zwijaną sekcją Ustawień, domyślnie rozwiniętą; toggle nie zmienia stanu pozostałych sekcji. Slug ma krótkie wyjaśnienie pod polem.
- **Model i Firestore:** pole `location` znika z modelu, dekodera i dokumentu; profil nie przechowuje współrzędnych. `addressText` pozostaje jedynym polem lokalizacyjnym. Brak zmian reguł Firestore poza usunięciem nieistniejącego już pola.
- **Uprawnienia i bezpieczeństwo:** usunięcie lokalizacji zmniejsza ilość danych publicznych; brak nowych uprawnień i brak ujawniania współrzędnych.
- **Przypadki brzegowe:** pusta lokalizacja nie wymaga już obsługi błędów; formularz nie waliduje współrzędnych; sekcja działa również przy braku profilu i przy błędzie zapisu.
- **Offline/PWA/mobile/dark:** brak mapy zmniejsza zależności sieciowe; sekcja musi działać na wąskich ekranach, w obu motywach i z dużymi celami dotykowymi.
- **Wydajność/koszt:** katalog nie ładuje Leaflet ani kafelków; mniej odczytów i mniejszy bundle.
- **Testy/akceptacja:** E2E obejmuje zwijanie sekcji, wyjaśnienie sluga i brak pól współrzędnych; testy mapy i markerów są usuwane.
- **Pozostałe ryzyko nieblokujące:** usunięcie mapy ogranicza wizualne odkrywanie profili; mitygacja to czytelna lista z adresem tekstowym (właściciel: produkt; status: nieblokujące).

## Uwagi implementacyjne

- **Porty Elm:** dodać flagę `initialPath` (obok `initialHash`) oraz port `pathChanged : (String -> msg) -> Sub msg`. W JS: `window.location.pathname` przy `Elm.Main.init` i listener `popstate`. Nie usuwać istniejącego `hashChanged`.
- **Rozpoznawanie ścieżki:** znormalizować końcowy `/`; pierwszy segment traktować jako slug tylko jeśli nie jest znaną trasą aplikacji ani slugiem zarezerwowanym. `/nasze-pasieki` ma pierwszeństwo przed slugiem.
- **Firestore:** odczyt publiczny przez `getDoc(doc(db, 'publicProfiles', slug))`; katalog przez `query(collection(db, 'publicProfiles'), where('published', '==', true), orderBy('updatedAt', 'desc'), limit(100))`. Wymagany indeks złożony `published ASC + updatedAt DESC` w `firestore.indexes.json`.
- **Wskaźnik profilu:** przy tworzeniu/zmianie sluga aktualizować `users/{uid}.publicProfileSlug` w tej samej transakcji co `publicProfiles/{slug}`. Wskaźnik jest źródłem prawdy dla „jeden profil na użytkownika”; przy starcie Ustawień sprawdzić, czy wskazany dokument istnieje, i wyczyścić osierocony wskaźnik.
- **Zmiana sluga:** wykonać jako sekwencję `setDoc(new)` → `deleteDoc(old)` z obsługą błędu; jeśli nowy slug zajęty, przerwać przed usunięciem starego. Docelowo rozważyć transakcję/batch, ale operacje na dwóch dokumentach i tak wymagają ostrożności.
- **Walidacja:** wspólna funkcja JS/Elm dla sluga; te same reguły w UI i w testach jednostkowych. Reguły Firestore mogą dodatkowo sprawdzać format i `slug == id`, ale nie zastąpią walidacji UI.
- **Markdown:** renderować w JS przez port `renderMarkdown : String -> Cmd msg` i odbierać `markdownRendered : (String -> msg) -> Sub msg`; nie wstrzykiwać HTML bez sanityzacji. Pamiętać o `rel`/`target` po sanityzacji.
- **Zdjęcie:** użyć `FileReader` + `Image` + `canvas.toDataURL('image/jpeg', 0.8)`; iterować jakość lub wymiary, jeśli wynik > 400 KB; pokazywać rozmiar po kompresji. Nie zapisywać oryginału.
- **Lokalizacja:** usunięta w całości — brak pól współrzędnych, brak `location`, brak mapy i geolokalizacji. Nie dodawać z powrotem bez nowej decyzji produktowej.
- **Sekcja Ustawień:** dodać `SectionPublicProfile` do `SettingsSection`, renderować nagłówek z `data-testid="settings-section-toggle-public-profile"` i treść z `data-testid="settings-section-public-profile"`; domyślnie dodać sekcję do `expandedSettingsSections`, aby była rozwinięta przy wejściu.
- **Wyjaśnienie sluga:** tekst pomocniczy w PL/EN pod polem slug, bez nowego portu; użyć istniejących tłumaczeń lub dodać klucze i18n.
- **Leaflet:** usunąć import/ładowanie mapy z `frontend/src/index.js`, zależność `leaflet` z `package.json` i powiązane testy E2E. Sprawdzić, czy katalog nadal spełnia limit 100 i stany puste.
- **Reguły:** autoryzować odczyt/zapis przez `users/{uid}.publicProfileSlug`; tworzenie profilu sprawdza wskaźnik po atomowej operacji (`getAfter`), a zmiana/usunięcie sprawdza dotychczasowy wskaźnik.
- **E2E:** rozszerzyć `window.__E2E__` o `publicProfiles` i ewentualnie flagę `path`, aby testować routing bez prawdziwego backendu.
- **Zależność:** usuwanie konta jest opisane w `self-service-account-deletion`; jeśli ta zmiana zostanie wdrożona wcześniej, profil trzeba czyścić ręcznie lub dodać tymczasowy przycisk usunięcia.
- **Testy:** `make elm_test` dla walidacji/dekoderów, `make rules_test` dla reguł, `make e2e_test` dla widoków publicznych. Nie uruchamiać runnerów bezpośrednio.
