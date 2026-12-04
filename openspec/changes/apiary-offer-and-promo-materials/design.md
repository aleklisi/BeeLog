# Design: Wsparcie oferty pasieki i materiałów promocyjnych z QR/NFC

## 1. Architektura i przepływ danych
- **Model danych:** Oferta jest częścią istniejącego dokumentu profilu publicznego pasieki (`publicProfiles/{uid}`), który przechowuje m.in. `slug`, `published`, `markdown`, `photoUrl`, `address`, `phone`.
- **Struktura oferty:**
  - `offerItems : List OfferItem` (maks. 20 pozycji)
  - `offerNoteMarkdown : String` (maks. 2000 znaków)
- **Struktura `OfferItem`:**
  - `id : String` (generowany lokalnie)
  - `name : String` (1–80 znaków)
  - `description : String` (maks. 300 znaków)
  - `priceText : String` (maks. 60 znaków, dowolny tekst)
  - `available : Bool` (domyślnie `true`)

## 2. Generowanie kodu QR i materiałów promocyjnych
- **Generowanie QR:** Wykorzystanie lokalnego pakietu npm `qrcode` w warstwie JavaScript (`index.js`). Komunikacja z Elm przez porty (`jsGenerateQr` -> `qrGenerated`).
- **Pobieranie:** Generowanie obiektów `Blob` w JS dla formatów PNG (min. 512×512 px z marginesem) oraz SVG.
- **Etykieta do druku:** Widok w Elm z arkuszem A4, zawierający nazwę pasieki, kod QR, pełny adres URL i opcjonalny telefon. Stylizacja wydruku przez reguły `@media print` w `styles.css`.

## 3. Integracja z NFC i Routing
- **NFC:** Zapis URL strony publicznej na tag NFC przy użyciu portów Web NFC zdefiniowanych w `apiary-nfc-link`.
- **Routing:** Publiczny adres URL ma postać `origin + '/' + slug`.

## 4. Bezpieczeństwo i Prywatność
- **Firestore Rules:** Odczyt publiczny dozwolony wyłącznie dla dokumentów z `published == true`. Zapis wyłącznie przez właściciela (`ownerUid == request.auth.uid`).
- **Sanityzacja:** Renderowanie `offerNoteMarkdown` przez ten sam bezpieczny parser co profil publiczny (brak surowego HTML, dozwolone protokoły `http`, `https`, `mailto`).
