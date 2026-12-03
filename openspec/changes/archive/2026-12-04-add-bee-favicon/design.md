# Design

## Context

Aplikacja BeeLog to statyczny frontend Elm budowany przez Vite. Źródłowy dokument HTML znajduje się w `frontend/index.html`, a Vite buduje go do `dist/index.html` (z dodatkowym krokiem `npm run build` przenoszącym zasoby). Firebase Hosting serwuje katalog `dist`. Obecnie dokument nie deklaruje żadnej ikony strony i w repozytorium nie ma plików favicon ani katalogu `public/`. Zobacz `proposal.md` — Why.

## Goals / Non-Goals

**Goals:**
- Jedna deklaratywna ikona pszczoły 🐝 działająca identycznie w dev i produkcji.
- Brak nowych zależności, binarnych assetów i zmian w konfiguracji Firebase/Vite.
- Ikona dostępna bez sieci (osadzona w dokumencie).
- Test E2E potwierdzający deklarację ikony w nagłówku strony.

**Non-Goals:**
- Ikony dla ekranu głównego urządzeń mobilnych (`apple-touch-icon`), manifestu PWA i powiadomień.
- Zmiana tytułu strony, meta `theme-color` lub innych elementów brandingu.
- Obsługa bardzo starych przeglądarek bez wsparcia SVG favicon.

## Decisions

### Decyzja: ikona jako inline SVG data URI w `frontend/index.html`
Dodać w `<head>` element:

```html
<link rel="icon" type="image/svg+xml" href="data:image/svg+xml,<svg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 100 100%22><text y=%22.9em%22 font-size=%2290%22>🐝</text></svg>">
```

Zalety:
- Brak pliku binarnego i brak kroku kopiowania assetów — Vite przenosi `<link>` do zbudowanego HTML bez zmian.
- Ikona jest częścią dokumentu, więc działa offline i nie wymaga dodatkowego requestu.
- Łatwa edycja i przegląd w diffie.

Rozważone alternatywy:
- **Plik `frontend/public/favicon.svg`** — wymaga utworzenia katalogu `public/`, polegania na kopiowaniu przez Vite i dodatkowego requestu; więcej ruchomych części przy tym samym efekcie.
- **Binarny `.ico`/`.png`** — wymaga narzędzi do generowania obrazu i utrzymywania assetu; emoji w SVG daje ten sam rezultat bez binariów.

### Decyzja: SVG z emoji przez element `<text>`
Ikona składa się z przezroczystego tła i emoji 🐝 wyśrodkowanego w kwadracie `viewBox="0 0 100 100"`. Rozmiar czcionki `90` i przesunięcie `y=".9em"` mieszczą glif w kadrze. Emoji jest renderowane przez font emoji systemu operacyjnego, więc dokładny wygląd może się różnić między platformami — jest to akceptowalne i spójne z naturą emoji.

### Decyzja: test E2E zamiast testu Elm
Favicon jest elementem statycznego HTML, a nie widoku Elm, więc test jednostkowy Elm nie ma tu zastosowania. Test Playwright w `e2e/branding.spec.js` otwiera `/`, pobiera `link[rel~="icon"]` i weryfikuje, że:
- element istnieje i ma `type="image/svg+xml"`,
- `href` zaczyna się od `data:image/svg+xml`,
- po `decodeURIComponent(href)` zawiera emoji 🐝.

Dzięki uruchomieniu testu przez Vite sprawdzana jest ścieżka developerska; ten sam dokument HTML trafia do builda produkcyjnego.

## Risks / Trade-offs

- **Różnice w renderowaniu emoji między systemami** → akceptowalne; ikona pozostaje czytelna jako pszczoła, a specyfikacja nie wymaga identycznego wyglądu pikselowego.
- **Starsze przeglądarki bez wsparcia SVG favicon** → wyświetlą domyślną ikonę; świadomie poza zakresem, nowoczesne przeglądarki obsługują SVG favicon.
- **Emoji w atrybucie `href` a kodowanie URL** → test dekoduje `href` i porównuje emoji, więc przechodzi niezależnie od tego, czy przeglądarka znormalizuje znak do percent-encoding.
- **Brak wpływu na istniejący layout i testy** → zmiana ogranicza się do `<head>` i nowego pliku testowego.
