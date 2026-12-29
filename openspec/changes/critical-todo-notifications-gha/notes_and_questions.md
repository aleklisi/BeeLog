# Grill me — notatki i pytania (`critical-todo-notifications-gha`)

## Fakty AI-resolvable (zweryfikowane w repozytorium i dokumentacji Firebase)

- **Koszt i plan:** FCM (Firebase Cloud Messaging) jest w pełni darmowy na planie Spark bez limitu wiadomości i bez karty. Cloud Functions (`onSchedule`) nie działają na Spark i wymagałyby Blaze — dlatego zgodnie z decyzją użytkownika używamy **GitHub Actions `schedule`**.
- **Istniejące workflowy:** repo używa już `.github/workflows/` (m.in. `ci.yml`, `deploy-prod.yml`, `firebase-hosting-merge.yml`) oraz sekretów kont serwisowych (`FIREBASE_SERVICE_ACCOUNT_BEE_LOG_PROD`).
- **Nieaktywne ule:** `isActive : Bool` w modelu `Hive` (`openspec/specs/aktywnosc-ula/spec.md`) wyklucza ule z To-Do — skrypt cron musi zachować tę samą zasadę.
- **Konflikt SW:** `offline-pwa-mode` wprowadza `/sw.js`; obsługa `push`/`notificationclick` powinna być współdzielona w jednym Service Workerze na scope `/`.

## Decyzje (potwierdzone)

1. **Architektura 100% za darmo + GitHub Actions (potwierdzone przez użytkownika 2026-12-29):** pozostajemy na planie Firebase Spark bez Cloud Functions i bez karty; harmonogram działa w GitHub Actions `schedule`, a pushy idą przez darmowy FCM.

## Ocena obszarów checklisty Grill me

- **Zachowanie produktu i przepływ użytkownika:** opt-in w `Settings → Ogólne`, wybór kategorii, deep link do `/panel/todo`, obsługa `denied`/`unsupported`.
- **Model danych oraz Cloud Firestore:** nowe prywatne podkolekcje `users/{uid}/notificationPrefs` i `users/{uid}/fcmTokens` + indeks `collectionGroup`.
- **Uprawnienia i bezpieczeństwo:** reguły `request.auth.uid == uid`; brak logowania e-maili, tokenów i treści notatek w logach GitHub Actions.
- **Przypadki brzegowe i stany błędów:** deduplikacja `lastNotifiedDate`, usuwanie martwych tokenów, `--dry-run`, pomijanie nieaktywnych uli, brak sekretów e-mail nie powoduje błędu.
- **Offline, PWA, mobile, `dark:`:** jeden Service Worker współdzielony z `offline-pwa-mode`; brak automatycznego promptu o uprawnienia (zgodnie z `privacy-and-consent` i Lighthouse).
- **Wydajność i koszt:** zapytanie tylko po użytkownikach z `pushEnabled == true`, mieści się z ogromnym zapasem w darmowym limicie Spark (50 000 odczytów/dzień); leniwy import `firebase/messaging` w przeglądarce.
- **Testy i kryteria akceptacji:** testy JS, reguł Firestore, Elm oraz ręczny `workflow_dispatch` z `dry_run=true`.

## Otwarte pytania (do decyzji właściciela przed zdjęciem `#TO_REVIEW`)

1. **Godzina wysyłki dziennego podsumowania (blokujące: nie, właściciel: właściciel repo):** czy domyślnie `06:00 UTC` (7:00 zimą / 8:00 latem w Polsce) jest odpowiednie?
2. **Kanał e-mail w v1 (blokujące: nie, właściciel: właściciel repo):** czy od razu podpinać darmowego dostawcę (np. Resend / Brevo SMTP), czy wdrożyć najpierw sam Web Push FCM? **Rekomendacja:** najpierw sam FCM (zero nowych kont i sekretów), e-mail jako prosty follow-up.
3. **Wpływ na `hive-note-photos` (blokujące dla #6, nie dla tego speca):** decyzja o pozostaniu na Spark oznacza, że `hive-note-photos` (Cloud Storage) wymaga później albo przejścia na Blaze, albo wyboru darmowego zewnętrznego storage'u (np. Cloudflare R2).
