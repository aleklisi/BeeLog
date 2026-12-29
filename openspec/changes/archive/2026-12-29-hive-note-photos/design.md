# Design: Zdjęcia w notatkach ula (`hive-note-photos`)

## Architecture

1. **Kompresja kliencka (`frontend/src/js/photoCompress.mjs`):**
   - Wejście: obiekt `File` (`image/jpeg`, `image/png`, `image/webp`).
   - Skalowanie proporcjonalne tak, by `max(width, height) <= 1280`.
   - Kodowanie przez `canvas.toBlob(..., 'image/webp', 0.8)` (z fallbackiem `'image/jpeg', 0.82`).
   - Walidacja wyniku: `blob.size <= 1_000_000` (1 MB); w razie przekroczenia ponowne zmniejszenie jakości lub czytelny błąd.
2. **Storage (`src/firebaseStorage.js` — lazy import):**
   - Ścieżka pliku: `apiaries/{apiaryId}/hives/{hiveId}/notes/{noteId}/{photoId}.{ext}`.
   - Upload przez `uploadBytes` + `getDownloadURL` dopiero po utworzeniu lub edycji notatki.
   - Metadane zapisywane w polu `attachments` dokumentu notatki:
     ```json
     {
       "path": "apiaries/.../notes/.../abc.webp",
       "url": "https://firebasestorage.googleapis.com/...",
       "contentType": "image/webp",
       "sizeBytes": 184231,
       "width": 1280,
       "height": 960
     }
     ```
3. **Security (`storage.rules` + `firestore.rules` + `firebase.json`):**
   - `storage.rules`:
     - Weryfikacja uprawnień pasieki (spójna z `firestore.rules`: `owner`/`editor` mogą pisać i usuwać, `viewer` tylko odczyt — przy użyciu `firestore.get(...)` dla dokumentu pasieczyska).
     - `allow write`: `request.resource.size < 1024 * 1024 && request.resource.contentType.matches('image/(jpeg|png|webp)')`.
     - Brak publicznego dostępu (`request.auth != null`).
   - `firebase.json`:
     - Dodać `"storage": { "rules": "storage.rules" }`.
     - Dodać `https://firebasestorage.googleapis.com` do `img-src` w `Content-Security-Policy`.
4. **UI (`Views/HiveNotes.elm`):**
   - W formularzu notatki: input `<input type="file" accept="image/jpeg,image/png,image/webp">` z limitem 2 załączników, podgląd miniatur z przyciskiem usunięcia, stan postępu uploadu.
   - Na liście notatek: siatka max 2 miniaturek z jawnymi atrybutami `width`/`height` i `loading="lazy"`; kliknięcie otwiera prosty modal/lightbox z przyciskiem `Escape`/zamknięcia i przyciskiem usunięcia (tylko dla `owner`/`editor`).
5. **Cleanup:**
   - Usunięcie pojedynczego zdjęcia lub całej notatki wywołuje `deleteObject` (z bezpieczną obsługą `storage/object-not-found`).
   - Usuwanie konta (`account-deletion`) usuwa pliki pod prefiksami pasiek należących do użytkownika przed usunięciem konta.

## Offline & Error Handling

- Gdy przeglądarka jest offline: zapis notatki tekstowej działa normalnie; próba uploadu zdjęcia wyświetla czytelny komunikat „Zdjęcia wymagają połączenia z internetem” i nie blokuje tekstu.
- Gdy upload częściowy się nie powiedzie (np. 1 z 2 zdjęć): notatka zostaje zapisana z udanym załącznikiem, a użytkownik dostaje komunikat o błędzie drugiego zdjęcia i możliwość ponowienia.

## Testing Strategy

- **Testy JS (`make test_js`):** kompresja / walidacja typu MIME i limitu 1 MB / limitu 2 zdjęć.
- **Testy reguł (`make rules_test`):** emulator Storage — `owner`/`editor` mogą wgrać obraz < 1 MB, `viewer` i obcy użytkownik dostają odmowę, plik > 1 MB lub `application/pdf` odrzucany.
- **Testy Elm (`make elm_test`):** dekodowanie notatek z i bez `attachments`, limit 2 zdjęć, renderowanie miniatur/lightboxa.
- **Testy E2E (`make e2e_test`):** dodanie notatki ze zdjęciem w trybie E2E/mockowanym, podgląd, usunięcie zdjęcia.
