# Design: Powiadomienia o krytycznych zadaniach To-Do (`critical-todo-notifications-gha`)

## Architecture Overview

```text
[Użytkownik w Ustawieniach → Ogólne]
        │  opt-in (Notification.requestPermission + FCM getToken z VAPID)
        ▼
[Cloud Firestore: Spark plan]
  users/{uid}/notificationPrefs/default
  users/{uid}/fcmTokens/{tokenId}
        ▲
        │  raz dziennie (0 6 * * * UTC) + workflow_dispatch
[GitHub Actions: critical-todo-notifications.yml]
        │  scripts/send-critical-todo-notifications.mjs (firebase-admin)
        ├── odczyt użytkowników z enabled == true
        ├── wyliczenie krytycznych zadań (aktywne ule, paski warrozy,
        │   wygryzanie matek, poławiacz pyłku, ramka pracy > 7 dni)
        ├── deduplikacja (lastNotifiedDate == today)
        ├── FCM multicast (darmowe!) + czyszczenie martwych tokenów
        └── (opcjonalnie) e-mail przez SMTP/Resend jeśli skonfigurowano sekrety
```

## Firestore Schema & Rules

### `users/{uid}/notificationPrefs/default`
```json
{
  "pushEnabled": true,
  "emailEnabled": false,
  "categories": {
    "varroaStrips": true,
    "queenHatching": true,
    "pollenTrap": true,
    "workFrame": true
  },
  "lastNotifiedDate": "2026-12-29",
  "updatedAt": "<Timestamp>"
}
```

### `users/{uid}/fcmTokens/{tokenId}`
```json
{
  "token": "<fcm-token>",
  "platform": "web",
  "lang": "pl",
  "updatedAt": "<Timestamp>"
}
```
(`tokenId` = stabilny hash tokena SHA-256, aby ponowna rejestracja na tym samym urządzeniu nadpisywała ten sam dokument zamiast tworzyć duplikaty.)

### `firestore.rules`
- `users/{uid}/notificationPrefs/{docId}`: `allow read, write: if request.auth != null && request.auth.uid == uid;`
- `users/{uid}/fcmTokens/{tokenId}`: `allow read, write: if request.auth != null && request.auth.uid == uid;`
- Żaden użytkownik nie może czytać ani modyfikować tokenów/preferencji innego użytkownika.

### Wydajność odczytów (Spark daily quota: 50 000 reads/dzień)
- Zamiast skanować wszystkie dokumenty wszystkich użytkowników, skrypt pobiera tylko `collectionGroup('notificationPrefs').where('pushEnabled', '==', true)` (wymaga prostego indeksu `collectionGroup` w `firestore.indexes.json`), a potem czyta dane tylko dla tych użytkowników, którzy włączyli powiadomienia i jeszcze nie dostali dzisiejszego podsumowania.
- Dla pojedynczego / małego grona pszczelarzy dzienne zużycie to dziesiątki–setki odczytów (< 1% darmowego limitu Spark).

## Client Integration (Web Push + Service Worker)

- Nowy leniwy moduł `frontend/src/js/notifications.mjs` — **nie** jest ładowany na ścieżce krytycznej startu (zgodnie z `lighthouse-v3-mobile-performance`).
- Używa `firebase/messaging` (`getMessaging`, `getToken`, `deleteToken`) z publicznym kluczem `VITE_FIREBASE_VAPID_KEY` (dev) / `VITE_FIREBASE_VAPID_KEY_PROD` (prod).
- **Współpraca z `offline-pwa-mode`:**
  - Unikamy konfliktu dwóch Service Workerów na scope `/`.
  - Obsługa zdarzenia `push` i `notificationclick` trafia do głównego Service Workera (`/sw.js`), który przekierowuje kliknięcie powiadomienia do `/panel/todo`.
  - Do czasu wdrożenia `offline-pwa-mode` można użyć minimalnego `/sw.js` rejestrowanego **wyłącznie** po kliknięciu „Włącz powiadomienia”.
- Przy wylogowaniu: próba usunięcia tokena bieżącego urządzenia z `fcmTokens` (bez blokowania wylogowania przy błędzie sieci).
- Przy usuwaniu konta (`account-deletion`): usunięcie `notificationPrefs` i `fcmTokens`.

## GitHub Actions Workflow & Script

- `.github/workflows/critical-todo-notifications.yml`:
  - `on.schedule`: `- cron: '0 6 * * *'`
  - `on.workflow_dispatch`: input `environment` (`prod` | `dev`), `dry_run` (`boolean`, domyślnie `true` przy ręcznym teście).
  - Node.js 24, uruchomienie `node scripts/send-critical-todo-notifications.mjs`.
  - Używa istniejących sekretów `FIREBASE_SERVICE_ACCOUNT_BEE_LOG_PROD` (dla prod) lub `FIREBASE_SERVICE_ACCOUNT_BEE_LOG` (dla dev).
  - Opcjonalne sekrety e-mail (`EMAIL_PROVIDER_API_KEY`, `EMAIL_FROM`): jeśli nie ustawione, kanał e-mail jest cicho pomijany.
- Deduplikacja: jeśli `lastNotifiedDate === todayIso` (strefa `Europe/Warsaw`), użytkownik jest pomijany (chyba że `--force`).
- Czyszczenie martwych tokenów: błędy `messaging/registration-token-not-registered` lub `messaging/invalid-registration-token` powodują automatyczne usunięcie dokumentu z `fcmTokens`.
- Bezpieczeństwo logów CI: skrypt **nie** loguje adresów e-mail, tokenów FCM ani treści notatek użytkowników — wyłącznie zagregowane statystyki (np. `checkedUsers=3, sent=2, prunedTokens=0, skipped=1`).

## Testing Strategy

- **Testy JS (`make test_js`):**
  - logika filtrowania krytycznych zadań (`varroaStrips`, `queenHatching`, `pollenTrap`, `workFrame`),
  - pomijanie nieaktywnych uli (`isActive == false`),
  - deduplikacja `lastNotifiedDate`,
  - formatowanie wiadomości PL/EN,
  - tryb `--dry-run` (zero wysyłek i zero zapisów).
- **Testy reguł (`make rules_test`):**
  - użytkownik może czytać/zapisywać tylko własne `notificationPrefs` i `fcmTokens`,
  - inny użytkownik i niezalogowany dostają odmowę.
- **Testy Elm (`make elm_test`):**
  - UI przełącznika i kategorii w `Views/Settings.elm`, obsługa stanów `permission denied` / `unsupported`.
- **Test ręczny (dev):** `workflow_dispatch` z `environment=dev, dry_run=true` i `dry_run=false`.
