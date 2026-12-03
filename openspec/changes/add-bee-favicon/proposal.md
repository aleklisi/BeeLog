# Change: Ikona pszczoły w karcie przeglądarki

## Why
Aplikacja BeeLog nie ma obecnie żadnej ikony strony (favicon), więc w karcie przeglądarki, zakładkach i historii wyświetlana jest domyślna ikona przeglądarki lub pusta kartka. Ikona z emoji pszczoły 🐝 nada aplikacji rozpoznawalną tożsamość wizualną bez konieczności tworzenia i utrzymywania binarnych zasobów graficznych.

## What Changes
- Dodać ikonę strony (favicon) wyświetlaną w karcie przeglądarki, opartą na emoji pszczoły 🐝.
- Ikona MUST być osadzona w dokumencie HTML jako lekki, wektorowy zasób (SVG w postaci data URI), bez zewnętrznych plików binarnych i bez zależności sieciowych.
- Ikona MUST być widoczna zarówno w środowisku developerskim (`npm run dev` / Vite), jak i w zbudowanej aplikacji serwowanej przez Firebase Hosting.
- Dodać test E2E weryfikujący obecność i poprawność ikony w nagłówku dokumentu.

## Capabilities

### New Capabilities
- `app-branding`: tożsamość wizualna aplikacji w przeglądarce — ikona strony (favicon) z emoji pszczoły, jej format i dostępność w środowisku dev oraz produkcji.

### Modified Capabilities
<!-- Brak zmian wymagań istniejących specyfikacji. -->

## Impact
- `frontend/index.html` — dodanie elementu `<link rel="icon">` w `<head>`.
- `e2e/` — nowy test Playwright weryfikujący favicon.
- Bez zmian w modelu Elm, Firestore, regułach bezpieczeństwa i konfiguracji Firebase.
