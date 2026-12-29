# Notes & Questions — Grill Me Review (`lighthouse-v2-audit-fixes`)

## Fakty AI-resolvable (zweryfikowane w repozytorium)

1. **Manifest `ai-catalog.json`**: `public/ai-catalog.json` istnieje i kopiuje się do `dist/ai-catalog.json`, ale brakuje `public/.well-known/ai-catalog.json`. Przez regułę rewrite `"source": "**", "destination": "/index.html"` w `firebase.json` żądanie `/.well-known/ai-catalog.json` zwraca HTML (`<!DOCTYPE ...`), co powoduje błąd `Malformed JSON in manifest` w Lighthouse 13.5.0.
2. **Plik `llms.txt`**: `public/llms.txt` używa backticków (`` `/` ``) zamiast linków Markdown (`[Label](url)`), przez co Lighthouse raportuje `File does not appear to contain any links.`
3. **Skrypt Google Sign-In (`/gsi/client`)**: `frontend/index.html:13` ładuje `https://accounts.google.com/gsi/client` bezwarunkowo na każdej stronie, mimo że `frontend/src/js/auth.mjs:11-44` używa go wyłącznie wtedy, gdy w DOM istnieje `#google-signin-button` i użytkownik nie jest zalogowany. To powoduje 18 ciasteczek 3rd-party, Chrome DevTools Issues oraz ~200 KiB nieużywanego JS/sieci na `/panel/ustawienia`.
4. **Preconnecty**: `frontend/index.html:8-11` deklaruje 4 preconnecty (`firebase.googleapis.com`, `accounts.google.com`, `beelog-4ec14.firebaseapp.com`, `www.googletagmanager.com`), które w raporcie v2 są oznaczone jako nieużywane, podczas gdy kandydatami LCP są `www.googleapis.com` (370 ms) i `firestore.googleapis.com` (330 ms).
5. **Eager bundling w `frontend/src/index.js`**: `frontend/src/index.js:3-13` importuje synchronicznie wszystkie 11 modułów JS (`queenRearing.mjs`, `notes.mjs`, `hives.mjs`, `apiaries.mjs`, `uliki.mjs`, `trello.mjs`, `publicProfile.mjs`, `settings.mjs`, `apiaryMap.mjs`, `subscriptions.mjs`, `auth.mjs`), co daje 112.9 KiB nieużywanego JS w `index-*.js` na `/panel/ustawienia`.
6. **Trello API**: W raporcie v2 `api.trello.com/.../lists?fields=...` pojawia się na ścieżce krytycznej (2 626 ms desktop / 2 179 ms mobile) podczas ładowania `/panel/ustawienia`.

## Obszary z checklisty Grill Me

- **Zachowanie produktu i przepływ użytkownika**: Zdalny przycisk logowania Google (`#google-signin-button`) nadal renderuje się dla niezalogowanych; sekcja Trello w ustawieniach pobiera listy/tablice po rozwinięciu lub żądaniu użytkownika.
- **Model danych oraz Cloud Firestore**: Bez zmian (brak nowych kolekcji, pól, indeksów i reguł).
- **Uprawnienia i bezpieczeństwo**: Zachowano obecne `Content-Security-Policy` w `firebase.json` (audyty CSP/Trusted Types są Unscored w Lighthouse 13.5).
- **Przypadki brzegowe i stany błędów**: Przy lazy-loadingu modułów portów w `index.js` należy zabezpieczyć kolejkę/rejestrację portów Elm, aby żadna komenda nie została zgubiona przed zakończeniem dynamicznego `import()`.
- **Offline, PWA, urządzenia mobilne i tryb ciemny (`dark:`)**: Główny cel zmiany to poprawa Mobile Performance (z 66) poprzez redukcję JS i usunięcie zapytań blokujących ze ścieżki krytycznej.
- **Wydajność oraz koszt odczytów i zapisów**: Brak dodatkowych odczytów/zapisów Firestore; redukcja niepotrzebnych zapytań sieciowych (`gsi/client`, `api.trello.com`).
- **Testy i kryteria akceptacji**: `make all_test` (`elm_test`, `e2e_test`, `test_openspec`) oraz ponowny audyt Lighthouse.

## Decyzje (potwierdzone / zastępcze do weryfikacji)

1. **Warunkowe ładowanie `/gsi/client`**: Ładować dynamicznie tylko dla niezalogowanego użytkownika, gdy `#google-signin-button` jest w DOM.
2. **Manifest ARD**: Dodać `public/.well-known/ai-catalog.json` z zachowaniem `public/ai-catalog.json`.
3. **Polityka `robots.txt` i CSP**: Zachować `Disallow: /panel/` oraz obecne CSP bez `require-trusted-types-for 'script'`.

## Otwarte pytania (do decyzji użytkownika — pozostawiają `#TO_REVIEW` w `spec.md`)

- **Pytanie 1 (opóźnienie zapytań Trello na `/panel/ustawienia`)**: Właściciel: użytkownik. Wpływ: zakres zmian w `Views/Settings.elm` i `trello.mjs`. Czy akceptujesz, aby listy/tablice Trello na `/panel/ustawienia` były pobierane dopiero po rozwinięciu sekcji Trello / kliknięciu „Odśwież”, zamiast automatycznie przy wejściu na `/panel/ustawienia`?
  - A. Pobierać dopiero po rozwinięciu sekcji Trello lub kliknięciu przycisku odświeżenia (Rekomendacja — usuwa 2.2–2.6 s opóźnienia ze ścieżki krytycznej).
  - B. Pobierać automatycznie, ale dopiero po pierwszym wyrenderowaniu strony (`requestIdleCallback` / `setTimeout`) — nie wymaga zmian w UI, ale nadal zużywa sieć w tle.
