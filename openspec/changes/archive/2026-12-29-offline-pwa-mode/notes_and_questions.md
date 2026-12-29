# Grill me — notatki i pytania (`offline-pwa-mode`)

## Fakty AI-resolvable (zweryfikowane w repozytorium)

- `public/` przed implementacją zawierało wyłącznie `llms.txt` i `robots.txt` — brak `manifest.webmanifest`, ikon PWA oraz Service Workera; po wdrożeniu istnieją `public/manifest.webmanifest`, `public/icons/` i `dist/sw.js` (generowany w buildzie).
- `src/firebaseFirestore.js` przed implementacją używał `getFirestore(app)` bez `persistentLocalCache`; teraz używa `initializeFirestore` z `persistentLocalCache` + `persistentMultipleTabManager` i fallbackiem do `memoryLocalCache`.
- `firebase.json` przed implementacją nie miał reguły `Cache-Control: no-cache` dla `/sw.js` ani manifestu, ale miał `immutable` dla `/assets/**`; teraz ma także `no-cache` dla `/sw.js` i `/manifest.webmanifest`.
- `openspec/specs/lighthouse-v3-mobile-performance/spec.md` wymaga utrzymania lekkiej ścieżki krytycznej — rejestracja SW musi być odroczona po pierwszym renderze.

## Ocena obszarów checklisty Grill me

- **Zachowanie produktu i przepływ użytkownika:** opisane (offline odczyt/zapis, banner offline, prompt aktualizacji).
- **Model danych oraz Cloud Firestore:** bez zmian schematu; wyłącznie włączenie `persistentLocalCache`.
- **Uprawnienia i bezpieczeństwo:** SW nie cache'uje odpowiedzi API; czyszczenie stanu przy wylogowaniu na współdzielonych urządzeniach.
- **Przypadki brzegowe i stany błędów:** fallback do `memoryLocalCache`, brak wymuszonego reloadu podczas edycji formularza, konflikt `last-write-wins`.
- **Offline, PWA, mobile, `dark:`:** główny cel zmiany; banner i toast zgodne z `Ui.Components` i `dark:`.
- **Wydajność i koszt:** brak dodatkowych odczytów; SW rejestrowany w `requestIdleCallback`; brak regresji Lighthouse.
- **Testy i kryteria akceptacji:** JS, Elm, Playwright (`setOffline(true)`).

## Decyzje (potwierdzone) i status pytań

Wszystkie pytania decyzyjne zostały rozstrzygnięte przez wdrożenie i prośbę właściciela o archiwizację (2026-12-29). Żadne pytanie nie blokuje już zdjęcia `#TO_REVIEW`.

1. **Strategia Service Workera — decyzja: B (własny generator `dist/sw.js`).** Właściciel: właściciel repo. Wpływ: zero nowych zależności, pełna kontrola precache i bypassu API; testy JS weryfikują listę precache i hosty bypass. Blokuje: nie.
2. **Wylogowanie i `clearIndexedDbPersistence` — decyzja: zawsze próbujemy wyczyścić trwały cache, z cichym fallbackiem, gdy inna karta trzyma lock.** Właściciel: właściciel repo. Wpływ: wylogowanie nie zawodzi; stan w pamięci jest czyszczony, a trwały cache jest usuwany, gdy to możliwe. Blokuje: nie.
