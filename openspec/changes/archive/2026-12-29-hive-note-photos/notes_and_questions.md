# Grill me — notatki i pytania (`hive-note-photos`)

## Fakty AI-resolvable (zweryfikowane w repozytorium)

- `firebase.json` nie ma obecnie sekcji `"storage"` ani reguł `storage.rules`; `img-src` w `Content-Security-Policy` nie zawiera jeszcze `https://firebasestorage.googleapis.com`.
- Współdzielenie pasiek używa ról `owner`/`editor`/`viewer` na dokumencie pasieczyska (`firestore.rules`).
- Usuwanie konta jest opisane w `openspec/specs/account-deletion/spec.md`.
- **Koszt / plan Firebase:** Cloud Storage for Firebase wymaga planu **Blaze** (pay-as-you-go; na planie Spark API zwraca błąd i nie można utworzyć bucketa). W Blaze istnieje darmowy limit miesięczny (no-cost tier), ale brak domyślnego twardego limitu wydatków — trzeba ustawić Budget Alerts.

## Ocena obszarów checklisty Grill me

- **Zachowanie produktu i przepływ użytkownika:** opisane (max 2 zdjęcia, miniatury, lightbox, usuwanie).
- **Model danych oraz Cloud Firestore:** addytywne opcjonalne pole `attachments` w notatce (brak migracji).
- **Uprawnienia i bezpieczeństwo:** `storage.rules` spójne z `firestore.rules` (`owner`/`editor`/`viewer`, tylko `image/*`, `< 1 MB`).
- **Przypadki brzegowe i stany błędów:** 3. zdjęcie, zły typ MIME, plik > 1 MB, offline, częściowy błąd uploadu, brak pliku (`object-not-found`).
- **Offline, PWA, mobile, `dark:`:** `accept="image/*"` pod aparat mobilny; upload wymaga sieci, ale nie blokuje zapisu tekstu.
- **Wydajność i koszt:** kompresja kliencka do 1280 px, lazy-import `firebaseStorage.js`, `loading="lazy"`, jawne `width`/`height` (brak CLS). **Uwaga: wymaga Blaze.**
- **Testy i kryteria akceptacji:** JS, reguły Storage (`make rules_test`), Elm, E2E.

## Decyzja właściciela (2026-12-29)

- **Status:** **ODRZUCONY — nie realizowany.**
- **Powód:** Cloud Storage for Firebase wymaga planu Blaze (niedostępny na darmowym planie Spark). Właściciel zapytał o możliwość darmowej realizacji na Sparku lub innej bezpłatnej opcji; po przedstawieniu alternatyw (osobne dokumenty w Firestore lub zewnętrzny storage) zdecydował, aby **nie robić tego speca** i zostawić go jako odrzucony.
- **Pytanie o offline (dla ewentualnego powrotu w przyszłości):** w v1 bez kolejkowania blobów w IndexedDB — czytelny komunikat offline i możliwość zapisania samej notatki tekstowej.

## Otwarte pytania (zamknięte decyzją o odrzuceniu)

1. **Plan Blaze / backend plików (blokujące: tak, właściciel: właściciel repo):**
   - A. Przejść na **Firebase Blaze** (z darmowym limitem miesięcznym + Budget Alerts w Google Cloud) — najprostsza integracja z Auth i regułami.
   - B. Zewnętrzny storage (np. Cloudflare R2) — brak karty w Firebase/Blaze, ale wymaga własnego backendu/proxy do podpisywania URL-i.
   - **Rekomendacja: A** (jeśli akceptujesz podpięcie karty i ustawienie Budget Alerts na np. 1–5 USD).
2. **Obsługa w trybie offline (blokujące: nie, właściciel: właściciel repo):** czy w v1 wystarczy zapis tekstu bez zdjęcia w offline, czy planować kolejkowanie blobów w IndexedDB w v2?
