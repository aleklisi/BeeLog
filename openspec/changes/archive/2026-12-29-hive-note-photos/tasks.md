# Tasks: Zdjęcia w notatkach ula (`hive-note-photos`)

## 1. Decyzja infrastrukturalna i reguły

- [ ] 1.1 Potwierdzić z właścicielem wybór backendu plików (Firebase Cloud Storage na planie Blaze + Budget Alerts vs alternatywny storage).
- [ ] 1.2 Dodać `storage.rules` (autoryzacja spójna z `firestore.rules`, tylko `image/*`, limit 1 MB) i zarejestrować w `firebase.json`.
- [ ] 1.3 Rozszerzyć `img-src` w `Content-Security-Policy` w `firebase.json` o `https://firebasestorage.googleapis.com`.

## 2. Kompresja i moduł Storage (JS)

- [ ] 2.1 Dodać `src/firebaseStorage.js` (leniwy import, obsługa emulatora Storage).
- [ ] 2.2 Dodać `frontend/src/js/photoCompress.mjs` (skalowanie max 1280 px, WebP/JPEG, walidacja MIME i rozmiaru).
- [ ] 2.3 Rozszerzyć `frontend/src/js/notes.mjs` o upload/usuwanie zdjęć (limit 2 szt./notatka), bezpieczną obsługę offline i usuwanie plików przy kasowaniu notatki/konta.

## 3. UI Elm

- [ ] 3.1 Dodać opcjonalne pole `attachments` do modelu i dekodera notatki (kompatybilność wsteczna ze starymi notatkami).
- [ ] 3.2 Dodać wybór pliku, miniatury, usuwanie i lightbox w `Views/HiveNotes.elm` (`Ui.Components`, `dark:`, jawne `width`/`height`, `loading="lazy"`).
- [ ] 3.3 Dodać tłumaczenia PL/EN oraz komunikaty błędów (limit, typ, rozmiar, offline).

## 4. Testy i weryfikacja

- [ ] 4.1 Dodać testy JS (`make test_js`) dla walidacji i kompresji zdjęć.
- [ ] 4.2 Dodać testy reguł Storage (`make rules_test`).
- [ ] 4.3 Dodać testy Elm (`make elm_test`) i E2E (`make e2e_test`).
- [ ] 4.4 Zweryfikować `make all_test` i `make build-dev` (brak Storage w bundlu startowym).
