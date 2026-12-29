# Proposal: Powiadomienia o krytycznych zadaniach To-Do — Spark + GitHub Actions + FCM (`critical-todo-notifications-gha`)

## Why

BeeLog automatycznie wykrywa krytyczne zadania pszczelarskie w widoku To-Do (m.in. termin wyjęcia pasków na warrozę po `dataDo`, zbliżające się wygryzanie matek w seriach hodowlanych, opróżnianie poławiacza pyłku). Pszczelarz dowiaduje się o nich jednak dopiero wtedy, gdy ręcznie otworzy aplikację.

Celem zmiany jest dostarczenie **100% darmowego** systemu dziennych powiadomień push (oraz opcjonalnie e-mail), który **nie wymaga planu Firebase Blaze ani podpinania karty kredytowej** — wykorzystuje darmowy **Firebase Cloud Messaging (FCM)** oraz harmonogram **GitHub Actions `schedule`**.

## What Changes

- **Opt-in powiadomień w Ustawieniach → Ogólne:**
  - Przełącznik „Powiadomienia o krytycznych zadaniach (push)” (domyślnie wyłączony).
  - Wybór kategorii krytycznych (domyślnie wszystkie włączone): wyjęcie pasków na warrozę, wygryzanie matek, opróżnianie poławiacza pyłku, ramka pracy (> 7 dni).
  - Opcjonalna zgoda na dzienne podsumowanie e-mail (jeśli skonfigurowano kanał e-mail w sekretach GitHub Actions).
  - Obsługa rejestracji/odsubskrybowania tokena Web Push (FCM) w przeglądarce oraz czytelne komunikaty przy odrzuconej zgodzie `Notification.permission === "denied"` lub braku wsparcia przeglądarki.
- **Przechowywanie preferencji i tokenów FCM w Firestore:**
  - Nowa prywatna podkolekcja/dokument użytkownika (np. `users/{uid}/notificationPrefs` oraz `users/{uid}/fcmTokens/{tokenId}`) z rygorystycznymi regułami w `firestore.rules` (tylko właściciel `request.auth.uid == uid` ma odczyt i zapis).
  - Czyszczenie tokenów i preferencji przy wylogowaniu (bieżące urządzenie) oraz przy usuwaniu konta (`account-deletion`).
- **Skrypt powiadomień Node.js (`scripts/send-critical-todo-notifications.mjs`):**
  - Łączy się z Firestore przez `firebase-admin` (konto serwisowe z GitHub Secrets).
  - Odczytuje tylko użytkowników z włączonymi powiadomieniami (unikając zbędnych odczytów).
  - Wylicza krytyczne zadania na bieżący dzień (z podziałem na zaległe / dziś), pomijając nieaktywne ule (`isActive == false`).
  - Sprawdza deduplikację (`lastNotifiedDate`), aby ponowne uruchomienie workflowu nie wysłało dwóch powiadomień tego samego dnia.
  - Wysyła zwięzłe powiadomienie FCM (tytuł, liczba krytycznych zadań, deep link do `/panel/todo`), usuwa nieaktualne tokeny (`messaging/registration-token-not-registered`).
  - Opcjonalnie wysyła e-mail (np. przez SMTP / Resend), **tylko** gdy w GitHub Secrets ustawiono odpowiednie zmienne.
- **Workflow GitHub Actions (`.github/workflows/critical-todo-notifications.yml`):**
  - Harmonogram `schedule` raz dziennie (np. `0 6 * * *` UTC ≈ 7:00–8:00 czasu lokalnego PL) + `workflow_dispatch` do ręcznego uruchomienia/testu.
  - Wykorzystuje istniejący sekret konta serwisowego (`FIREBASE_SERVICE_ACCOUNT_BEE_LOG_PROD` dla prod; opcjonalny wybór środowiska przy `workflow_dispatch`).
  - Obsługa trybu `--dry-run` (loguje podsumowanie bez wysyłania pushy/e-maili).
- **Współpraca z `offline-pwa-mode`:**
  - Obsługa zdarzeń push w tym samym Service Workerze (`/sw.js`) lub dedykowanym scope bez konfliktu dwóch SW na `/`.

Poza zakresem:
- Firebase Cloud Functions (`onSchedule`) i plan Blaze.
- Powiadomienia w czasie rzeczywistym co minutę (cron GitHub Actions służy do dziennego podsumowania; może mieć kilka–kilkanaście minut opóźnienia).
- Wysyłka SMS.
- Rozsyłanie szczegółowych danych pasieki na zewnętrzne usługi analityczne.

## Decisions

1. **Architektura 100% free bez Blaze:** GitHub Actions `schedule` + `firebase-admin` + darmowy FCM (Spark plan, zero karty kredytowej). *Status: potwierdzona przez użytkownika (2026-12-29).*
2. **Domyślna częstotliwość:** raz dziennie rano (`0 6 * * *` UTC) jako pojedyncze podsumowanie krytycznych zadań per użytkownik, z deduplikacją po dacie (`lastNotifiedDate`). *Status: propozycja (do potwierdzenia przez właściciela).*
3. **Kanał główny i opcjonalny:** FCM Web Push jako kanał główny (bez dodatkowych kont); e-mail jako opcjonalny dodatek aktywowany wyłącznie przy obecności sekretu SMTP/Resend. *Status: propozycja.*
4. **Opt-in i domyślne wyłączenie:** użytkownik sam włącza powiadomienia w Ustawieniach → Ogólne; nie prosimy o `Notification.requestPermission()` automatycznie przy pierwszym wejściu. *Status: propozycja (zgodna z `privacy-and-consent` i dobrymi praktykami Lighthouse).*
5. **Brak wpływu na plan Blaze dla `hive-note-photos`:** decyzja o zostaniu na Spark oznacza, że `hive-note-photos` pozostaje zablokowane do czasu decyzji o Blaze lub wyborze darmowego zewnętrznego storage'u. *Status: fakt.*

## Capabilities

### New Capabilities

- `critical-todo-notifications-gha`: opt-in powiadomień Web Push (FCM) i opcjonalnego e-maila dla krytycznych zadań To-Do, prywatne przechowywanie tokenów/preferencji w Firestore, codzienny workflow GitHub Actions z deduplikacją i trybem dry-run.

### Modified Capabilities

- Brak (nowa delta; przy implementacji dopisać czyszczenie `fcmTokens`/`notificationPrefs` do przepływu `account-deletion`).

## Impact

- Pliki: `.github/workflows/critical-todo-notifications.yml`, `scripts/send-critical-todo-notifications.mjs`, `frontend/src/js/notifications.mjs` (leniwy import), `Views/Settings.elm`, `I18n/Settings.elm`, `firestore.rules` + `firestore.indexes.json` (jeśli potrzebny indeks dla zapytania po użytkownikach z opt-in), `firebase.json` (nagłówek/CSP dla `fcmregistrations.googleapis.com` jeśli wymagany), testy JS/Elm/reguł.
- Sekrety / zmienne GitHub: istniejący `FIREBASE_SERVICE_ACCOUNT_BEE_LOG_PROD` (prod) + `VITE_FIREBASE_VAPID_KEY` / `VITE_FIREBASE_VAPID_KEY_PROD` (publiczny klucz VAPID z konsoli Firebase → Cloud Messaging → Web Push certificates) + opcjonalne sekrety SMTP/Resend dla e-maili.
