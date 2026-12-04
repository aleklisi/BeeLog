# Proposal

## Why
Zasoby BeeLog (ule, uliki, ramki hodowlane, pasieczyska, publiczny profil pasieki) mają linki NFC, ale wydrukowany kod QR jest statyczny: zmiana celu wymaga ponownego druku. Pszczelarz potrzebuje jednego, trwałego kodu QR na etykiecie, który można później przekierować na inny zasób bez wymiany naklejki. Rozwiązaniem jest stabilny krótki adres `/q/{code}` i mapowanie w Firestore, które można zmienić po wydrukowaniu.

## What Changes
- Dodanie stabilnego, path-based adresu `/q/{code}` obsługiwanego przez SPA rewrite Firebase Hosting.
- Dodanie kolekcji mapowań `qrMappings/{code}` z kodem, właścicielem, typem i identyfikatorem celu, ścieżką docelową, flagą aktywności i znacznikami czasu.
- Generowanie nieodgadywalnych kodów 6–8 znaków w alfabecie base32/URL-safe z kontrolą kolizji.
- Publiczny odczyt aktywnego mapowania (bez danych osobowych) i przekierowanie w aplikacji na zasób docelowy; reguły Firestore nadal chronią sam zasób.
- Sekcja „Kod QR” w ustawieniach zasobu: generowanie, podgląd QR, kopiowanie `/q/{code}`, pobieranie PNG/SVG, zmiana celu i dezaktywacja.
- Zmiana celu bez ponownego drukowania kodu QR.
- Obsługa błędów: nieznany/nieaktywny kod, brak dostępu do prywatnego zasobu, brak sieci, usunięty zasób.
- Zachowanie spójności z BeeLog (Elm MVU, Firestore, `dark:`, i18n PL/EN, testy `make test_openspec`, `make elm_test`, `make e2e_test`, `make rules_test`).

## Decisions

### Adres i routing
- Krótki adres ma postać `origin + '/q/' + code` (path-based, bez fragmentu `#`). Firebase Hosting rewrite'uje wszystkie ścieżki do `index.html`, więc `/q/{code}` działa po odświeżeniu i po bezpośrednim wejściu.
- `frontend/src/index.js` przy starcie sprawdza `window.location.pathname`. Jeżeli pasuje do `^/q/([2-9A-HJKMNP-TV-Z]{6,8})/?$` (po normalizacji do wielkich liter), uruchamia rozwiązywanie mapowania **przed** inicjalizacją widoku Elm.
- Po znalezieniu aktywnego mapowania JS wykonuje `history.replaceState(null, '', nextUrl)` i emituje odpowiednie zdarzenie (`hashchange` dla ścieżek `#...`, `popstate`/ponowne użycie routera dla ścieżki publicznej). Dla `targetPath` zaczynającego się od `#` `nextUrl` musi być ścieżką absolutną: `'/' + targetPath` (samo `replaceState('#hive/...')` dałoby `/q/{code}#hive/...`). Dzięki `replaceState` przycisk „wstecz” wraca do strony sprzed skanu, a nie do `/q/{code}`.
- `targetPath` jest kanoniczną ścieżką wewnętrzną aplikacji:
  - `#hive/{apiaryId}/{hiveId}`
  - `#ulik/{apiaryId}/{ulikId}`
  - `#breeding-frame/{frameId}`
  - `#apiary/{apiaryId}`
  - `/{slug}` dla publicznego profilu pasieki
- Wartości spoza tej listy są odrzucane przy zapisie i przy rozwiązywaniu. Zapobiega to open redirect i przekierowaniom na zewnętrzne domeny.
- Jeżeli ścieżka `/q/{code}` jest niepoprawna lub mapowanie nie istnieje, aplikacja pokazuje ekran „Nie znaleziono kodu QR” z linkiem do strony głównej; nie wykonuje przekierowania.

### Model mapowania
- Kolekcja: `qrMappings/{code}`. Identyfikator dokumentu jest jednocześnie kodem w adresie.
- Pola:
  - `code : String` — znormalizowany kod (wielkie litery), zgodny z `^[2-9A-HJKMNP-TV-Z]{6,8}$` (alfabet Crockford bez znaków dwuznacznych);
  - `ownerUid : String` — uid właściciela mapowania i zasobu;
  - `targetType : String` — jedna z wartości `hive`, `ulik`, `breedingFrame`, `apiary`, `publicProfile`;
  - `targetId : String` — identyfikator zasobu; dla `publicProfile` jest to `slug`, **nie** uid;
  - `targetPath : String` — kanoniczna ścieżka z sekcji „Adres i routing”;
  - `active : Bool` — czy kod ma się rozwiązywać;
  - `createdAt`, `updatedAt` — znaczniki czasu serwera (`serverTimestamp`).
- Mapowanie nie zawiera nazw zasobów, adresów, telefonów, e-maili ani innych danych osobowych. Kod jest nieprzezroczysty i sam nie ujawnia celu.
- Jeden zasób może mieć wiele mapowań (np. kilka wydrukowanych etykiet), ale interfejs domyślnie pokazuje jedno aktywne mapowanie na zasób. Zmiana celu aktualizuje istniejące mapowanie zamiast tworzyć nowe.
- Dezaktywacja ustawia `active = false`; nie usuwa dokumentu, aby zachować historię i możliwość reaktywacji. Trwałe usunięcie pozostaje poza zakresem MVP.

### Generowanie kodu
- Kod ma domyślnie **7** znaków z 30-znakowego alfabetu Crockford base32 bez znaków dwuznacznych: `23456789ABCDEFGHJKMNPQRSTVWXYZ` (bez `0`, `O`, `1`, `I`, `L`, `U`). Dopuszczalny zakres 6–8 znaków, ale UI generuje 7 (ok. 34 bity entropii).
- Losowanie odbywa się przez `crypto.getRandomValues` po stronie JS; nie używamy `Math.random` do kodu produkcyjnego.
- Kolizję wykrywamy przez próbę utworzenia dokumentu (`setDoc` bez `merge`). Istniejący dokument powoduje odmowę reguł lub błąd `already-exists`; aplikacja traktuje to jako kolizję i ponawia losowanie maksymalnie 5 razy, po czym pokazuje błąd.
- Kod jest normalizowany do wielkich liter i przycinany. Małe litery w adresie `/q/abc...` są akceptowane i normalizowane.
- Kod nie zmienia się przy zmianie celu, dezaktywacji ani reaktywacji.

### Rozwiązywanie i dostęp
- Publiczny odczyt odbywa się przez `getDoc(doc(db, 'qrMappings', code))`. Reguły pozwalają na publiczny `get` wyłącznie dla `active == true`; `list` dla niezalogowanych jest zabroniony, aby uniemożliwić enumerację.
- Właściciel może odczytać swoje mapowania (także nieaktywne) przez zapytanie `where('ownerUid', '==', uid)`, aby wyświetlić je w ustawieniach zasobu.
- Po odczycie mapowania aplikacja nawiguje do `targetPath`. Nie omija reguł Firestore: jeżeli cel jest prywatny, a użytkownik nie jest właścicielem lub nie jest zalogowany, docelowy widok pokazuje „brak dostępu” lub prosi o logowanie.
- Publiczny profil (`publicProfile`) jest celem publicznym i nie wymaga logowania; jego dostępność zależy od publikacji profilu w `apiary-public-page-and-directory`.
- Jeżeli zasób docelowy został usunięty, aplikacja pokazuje „Nie znaleziono zasobu” i nie zostawia pustego ekranu. Właściciel widzi w ustawieniach sugestię zmiany celu.
- Rozwiązywanie nie zapisuje mapowania, nie zwiększa licznika i nie wysyła danych do analityki.

### Interfejs użytkownika
- Sekcja „Kod QR” pojawia się w ustawieniach zasobu: ul, ulik, ramka hodowlana, pasieczysko oraz publiczny profil pasieki (w sekcji promocji).
- Dostępne akcje:
  - „Wygeneruj kod QR” — tworzy mapowanie i pokazuje kod;
  - podgląd kodu QR i pełny adres `/q/{code}`;
  - „Kopiuj link”;
  - „Pobierz PNG” i „Pobierz SVG” (lokalne generowanie, wspólne narzędzie QR z `apiary-offer-and-promo-materials`);
  - „Zmień cel” — wybór innego zasobu właściciela i aktualizacja `targetType`, `targetId`, `targetPath`;
  - „Dezaktywuj” / „Aktywuj”.
- Wszystkie akcje zapisu są dostępne wyłącznie dla właściciela mapowania. UI ukrywa akcje dla użytkowników bez uprawnień, a reguły Firestore egzekwują to niezależnie.
- Interfejs pokazuje stan „Aktywny” lub „Nieaktywny” oraz informację, że zmiana celu nie wymaga ponownego druku.
- Jeżeli zmiana `apiary-offer-and-promo-materials` nie jest jeszcze wdrożona, narzędzie QR jest współdzielone w ramach tej zmiany (wydzielony moduł/port), a nie duplikowane.
- Wszystkie teksty PL/EN, `dark:`, responsywność i dostępność dotykowa zgodnie z resztą aplikacji.

### Bezpieczeństwo
- Zapis (create/update/delete) tylko dla zalogowanego właściciela: `request.auth.uid == resource.data.ownerUid` (create: `request.resource.data.ownerUid == request.auth.uid`).
- Aktualizacja nie może zmienić `code` ani `ownerUid`; reguły sprawdzają niezmienność tych pól.
- Publiczny `get` aktywnego mapowania ujawnia wyłącznie `targetType`, `targetId` i `targetPath` — bez danych osobowych.
- Kody są nieodgadywalne (ponad 34 bity entropii dla 7 znaków z 30-znakowego alfabetu). Brak rate limitingu po stronie klienta jest świadomym ograniczeniem MVP; w razie nadużyć należy rozważyć App Check lub funkcję serwerową. Nie dodajemy limitu w tej zmianie.
- `targetPath` jest walidowany po stronie klienta i w regułach (lub w funkcji pomocniczej) pod kątem dozwolonych wzorców; brak walidacji mógłby prowadzić do open redirect.
- Kod QR koduje wyłącznie `origin + '/q/' + code`; nie zawiera tokenów, danych zasobu ani parametrów śledzących.

### Testy
- Testy jednostkowe Elm: walidacja formatu kodu, normalizacja wielkości liter, mapowanie `targetType` → dozwolony `targetPath`, budowa adresu QR, odrzucanie zewnętrznych ścieżek.
- Testy reguł Firestore: publiczny `get` aktywnego mapowania, odmowa dla nieaktywnego, odmowa `list` bez logowania, zapis tylko właściciela, niezmienność `code` i `ownerUid`.
- Testy E2E: wygenerowanie kodu, kopiowanie, pobranie PNG/SVG, wejście na `/q/{code}` i przejście do celu, zmiana celu bez zmiany kodu, dezaktywacja, nieznany kod, brak sieci.
- Testy E2E nie wymagają prawdziwego aparatu; skan QR jest symulowany przez bezpośrednie wejście na `/q/{code}`.
- Testy wizualne/komponentowe: `dark:`, PL/EN, układ mobilny.

## Capabilities

### New Capabilities

- `dynamic-qr-nfc-mapping`: Owner-managed reusable QR mappings to supported BeeLog resource destinations.

### Modified Capabilities

None. Existing NFC, public-page, and QR-renderer behavior is integrated with but not redefined by this capability.

## Impact
- Affected specs: `dynamic-qr-nfc-mapping` (nowa zdolność), `nfc-and-data` (spójność linków NFC), `apiary-public-page-and-directory` (cel publiczny), `apiary-offer-and-promo-materials` (wspólne narzędzie QR i sekcja promocji).
- Affected code: `frontend/src/index.js` (routing `/q/`, rozwiązywanie, porty QR), `frontend/src/Main.elm` (sekcja „Kod QR”, akcje, komunikaty), `frontend/src/Views/*` (ustawienia zasobów), `frontend/src/Types/*`, `frontend/src/I18n.elm`, `firestore.rules`, testy `frontend/tests/*`, `e2e/*`, `scripts/firestore-rules-test.mjs`.
- Nowa zależność npm: `qrcode` (jeśli nie zostanie dodana przez `apiary-offer-and-promo-materials`). Brak backendu, Cloud Functions i zewnętrznych serwisów QR.
- Ryzyko: publiczny odczyt mapowania ujawnia identyfikatory zasobów; mitygacja: brak danych osobowych, nieodgadywalne kody, reguły chroniące zasoby.
- Ryzyko: brak rate limitingu; mitygacja: świadoma decyzja MVP, możliwość dodania App Check/funkcji w przyszłości.

## Pytania i odpowiedzi

1. Domyślny kod ma 7 znaków Crockford Base32; zwiększenie długości wymaga osobnego uzasadnienia bezpieczeństwa lub zgodności.
2. W MVP można dezaktywować i reaktywować mapowanie, ale nie usuwać go trwale.
3. Właściciel może zmienić cel na dowolny obsługiwany zasób, w tym inny typ, po walidacji własności.
4. Publiczne mapowanie ujawnia `targetType` wyłącznie jako kategorię potrzebną do routingu; nie ujawnia właściciela ani prywatnych danych.
5. Linki działają pod root domeny Firebase (`origin + '/q/' + code`); hosting pod dodatkowym prefiksem ścieżki pozostaje poza zakresem. Zmiana deploymentowa przewiduje osobną domenę per klient, nie subpath.
6. Licznika skanów nie dodajemy; unikamy zapisu przy każdym publicznym odczycie.
