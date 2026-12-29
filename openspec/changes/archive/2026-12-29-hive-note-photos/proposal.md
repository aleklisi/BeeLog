# Proposal: Zdjęcia w notatkach ula (`hive-note-photos`)

> [!WARNING]
> **Status: ODRZUCONY (2026-12-29) — nie realizowany.**
> Cloud Storage for Firebase wymaga planu Blaze (niedostępny na darmowym planie Spark). Właściciel zdecydował o rezygnacji z tej funkcji i pozostawieniu specyfikacji jako odrzuconej.

## Why

Notatki tekstowe z przeglądu często nie oddają dobrze szczegółów wizualnych — np. wyglądu czerwiu, mateczników, zapasów pokarmu czy objawów chorób (grzybica, zgnilec, deformacje skrzydeł). Dodanie możliwości dołączania 1–2 skompresowanych zdjęć do notatki ula znacząco ułatwia dokumentowanie stanu rodziny i konsultacje (np. między współpracownikami współdzielonej pasieki).

> [!IMPORTANT]
> **Wymaganie kosztowe / plan Firebase:** Cloud Storage for Firebase wymaga obecnie planu **Blaze (pay-as-you-go)** — na darmowym planie Spark nie można tworzyć ani używać bucketów Storage. W ramach planu Blaze obowiązuje jednak darmowy limit miesięczny (no-cost tier); zaleca się ustawienie **Budget Alerts** w Google Cloud Console. Decyzję o przejściu na Blaze (albo użyciu zewnętrznego storage'u typu Cloudflare R2) należy podjąć przed rozpoczęciem implementacji.

## What Changes

- **Kompresja po stronie klienta:** przed wysłaniem zdjęcie jest skalowane (np. max dłuższy bok `1280 px`) i kompresowane do WebP/JPEG (celowo ≤ 300–400 KB) na `<canvas>`, co minimalizuje koszty transferu i storage'u oraz czas wysyłania na słabym łączu terenowym.
- **Limit załączników:** maksymalnie **2 zdjęcia na jedną notatkę ula**, dozwolone typy MIME: `image/jpeg`, `image/png`, `image/webp`.
- **Metadane w dokumencie notatki:** opcjonalne pole `attachments` (lista obiektów `{ path, url, contentType, sizeBytes, width, height }`) na istniejącym dokumencie notatki; stare notatki bez `attachments` działają bez zmian.
- **Moduł Firebase Storage (`src/firebaseStorage.js` + `storage.rules`):**
  - Ładowany leniwie dopiero przy dodawaniu/usuwaniu zdjęcia (nie wchodzi do bundla startowego).
  - Ścieżka w buckecie: `apiaries/{apiaryId}/hives/{hiveId}/notes/{noteId}/{photoId}.webp` (lub `.jpg`).
  - Reguły `storage.rules` zsynchronizowane z modelem uprawnień pasieki (właściciel/`editor` mogą dodawać i usuwać, `viewer` tylko odczyt, limit rozmiaru pliku ≤ 1 MB, tylko obrazy).
- **UI w `Views/HiveNotes.elm`:**
  - Przycisk „Dodaj zdjęcie” (z obsługą aparatu mobilnego `accept="image/*"`), podgląd miniatur przed zapisem z możliwością usunięcia, lazy-loaded lightbox po kliknięciu zdjęcia na liście notatek, jawne `width`/`height` (brak CLS).
- **Usuwanie:** usuwanie notatki lub zdjęcia usuwa powiązany plik ze Storage; usuwanie konta usuwa zdjęcia należące do pasiek użytkownika (rozszerzenie przepływu `account-deletion`).
- **CSP w `firebase.json`:** dodanie `https://firebasestorage.googleapis.com` do `img-src` (oraz `storage.rules` w `firebase.json`).

Poza zakresem:
- Wideo, pliki PDF lub nieograniczone galerie.
- Publiczne wyświetlanie zdjęć z prywatnych notatek w katalogu publicznym.
- Automatyczna analiza zdjęć (AI/CV).

## Decisions

1. **Warstwa przechowywania:** Cloud Storage for Firebase (wymaga planu **Blaze** z darmowym limitem miesięcznym i Budget Alert). Alternatywa: zewnętrzny obiektowy storage (np. Cloudflare R2) — wymaga własnego endpointu/proxy. *Status: blokujące pytanie decyzyjne do właściciela.*
2. **Limit i kompresja:** maks. 2 zdjęcia per notatka, kompresja kliencka do max 1280 px (WebP z fallbackiem JPEG), twardy limit 1 MB w `storage.rules`. *Status: propozycja.*
3. **Brak przechowywania base64 w Firestore:** celowo nie zapisujemy zdjęć jako base64 w dokumentach notatek (limit 1 MB/dokument, szybki wzrost kosztów odczytu list). *Status: rekomendacja.*
4. **Dostępność offline:** jeśli użytkownik nie ma sieci podczas dodawania zdjęcia, w v1 pokazujemy czytelny komunikat i pozwalamy zapisać samą notatkę tekstową bez zdjęcia (bez kolejkowania binarnych blobów w IndexedDB). *Status: propozycja.*

## Capabilities

### New Capabilities

- `hive-note-photos`: dodawanie, kompresja, podgląd (lightbox) i usuwanie maksymalnie 2 zdjęć przy notatce ula z kontrolą dostępu w `storage.rules` i czyszczeniem przy usuwaniu konta.

### Modified Capabilities

- Brak (nowa delta; przy archiwizacji należy zsynchronizować spójność wymagań z `account-deletion` i `firestore-access-control`).

## Impact

- Pliki: nowy `src/firebaseStorage.js`, `storage.rules`, `firebase.json` (sekcja `"storage"` + `img-src`), `frontend/src/js/notes.mjs`, `Views/HiveNotes.elm`, `Types/Decoders.elm`, `I18n/*`, przepływ `account-deletion`.
- Wymagania infrastrukturalne: włączenie Cloud Storage w obu projektach Firebase (`beelog-4ec14`, `bee-log-prod`) na planie Blaze + reguły `storage.rules` + Budget Alerts.
