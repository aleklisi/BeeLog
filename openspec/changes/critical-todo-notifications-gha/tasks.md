# Tasks: Powiadomienia o krytycznych zadaniach To-Do (`critical-todo-notifications-gha`)

## 1. Reguły Firestore i konfiguracja indeksów

- [ ] 1.1 Dodać reguły dostępu dla `users/{uid}/notificationPrefs/{docId}` i `users/{uid}/fcmTokens/{tokenId}` w `firestore.rules` (wyłącznie właściciel).
- [ ] 1.2 Dodać indeks `collectionGroup` dla `notificationPrefs` (`pushEnabled`) w `firestore.indexes.json` (oraz `emailEnabled`, jeśli kanał e-mail będzie aktywny).
- [ ] 1.3 Dodać obsługę usuwania `notificationPrefs` i `fcmTokens` do przepływu `account-deletion`.

## 2. Klient Web Push (FCM) i UI w Ustawieniach

- [ ] 2.1 Dodać obsługę `VITE_FIREBASE_VAPID_KEY` / `VITE_FIREBASE_VAPID_KEY_PROD` w konfiguracji środowiska i `README.md`.
- [ ] 2.2 Utworzyć leniwie ładowany moduł `frontend/src/js/notifications.mjs` (`getToken`/`deleteToken`, zapis preferencji i tokena SHA-256, obsługa `denied`/`unsupported`).
- [ ] 2.3 Dodać obsługę zdarzeń `push` i `notificationclick` (deep link `/panel/todo`) w Service Workerze bez konfliktu z `offline-pwa-mode`.
- [ ] 2.4 Dodać sekcję „Powiadomienia” w `Views/Settings.elm` (zakładka `Ogólne`): przełącznik opt-in, wybór kategorii krytycznych, tłumaczenia PL/EN, `Ui.Components` i `dark:`.
- [ ] 2.5 Upewnić się, że wylogowanie usuwa token bieżącego urządzenia (z cichym fallbackiem przy błędzie sieci).

## 3. Skrypt cron i workflow GitHub Actions

- [ ] 3.1 Utworzyć `scripts/send-critical-todo-notifications.mjs` z obsługą `--env`, `--dry-run`, `--force`, deduplikacją `lastNotifiedDate` (strefa `Europe/Warsaw`), filtrowaniem nieaktywnych uli, wysyłką FCM, usuwaniem martwych tokenów i logowaniem wyłącznie zagregowanych statystyk.
- [ ] 3.2 Dodać opcjonalny adapter e-mail aktywowany wyłącznie gdy ustawione są sekrety SMTP/Resend.
- [ ] 3.3 Utworzyć `.github/workflows/critical-todo-notifications.yml` (`schedule: '0 6 * * *'` + `workflow_dispatch` z `environment` i `dry_run`).

## 4. Testy i weryfikacja

- [ ] 4.1 Dodać testy JS (`make test_js`) dla ewaluacji krytycznych zadań, deduplikacji, formatowania PL/EN i `--dry-run`.
- [ ] 4.2 Dodać testy reguł Firestore (`make rules_test`) dla `notificationPrefs` i `fcmTokens`.
- [ ] 4.3 Dodać testy Elm (`make elm_test`) dla UI preferencji i stanów uprawnień przeglądarki.
- [ ] 4.4 Zweryfikować `make all_test` oraz uruchomienie `workflow_dispatch` w trybie `dry_run=true` na środowisku `dev`.
