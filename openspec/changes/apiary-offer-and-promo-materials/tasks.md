# Tasks: Wsparcie oferty pasieki i materiałów promocyjnych z QR/NFC

- [ ] 1. **Model danych i dekodery**
  - [ ] 1.1. Zdefiniować typy `OfferItem` i pola oferty w modelach Elm (`Types/Core.elm` lub odpowiedni plik).
  - [ ] 1.2. Zaktualizować dekodery i kodery JSON dla profilu publicznego z uwzględnieniem `offerItems` i `offerNoteMarkdown`.
  - [ ] 1.3. Napisać testy jednostkowe dekoderów oraz walidacji oferty (limit 20 pozycji, wymagana nazwa, długości).

- [ ] 2. **Edytor oferty w Ustawieniach**
  - [ ] 2.1. Dodać sekcję edycji oferty w widoku ustawień profilu publicznego.
  - [ ] 2.2. Zaimplementować dodawanie, edycję, usuwanie oraz zmianę kolejności pozycji oferty.
  - [ ] 2.3. Dodać przełącznik dostępności (`available`) dla każdej pozycji.

- [ ] 3. **Publiczna strona pasieki i podgląd**
  - [ ] 3.1. Zaimplementować renderowanie sekcji oferty na stronie `/{slug}` (pozycje dostępne przed niedostępnymi, wyciszenie niedostępnych, ukrycie przy pustej ofercie).
  - [ ] 3.2. Zapewnić obsługę `dark:` i responsywności w widoku publicznym.

- [ ] 4. **Kod QR i materiały promocyjne**
  - [ ] 4.1. Zainstalować pakiet npm `qrcode` i skonfigurować porty Elm ↔ JS w `index.js`.
  - [ ] 4.2. Zaimplementować generowanie i podgląd kodu QR oraz akcje pobierania PNG i SVG.
  - [ ] 4.3. Zaimplementować widok etykiety A4 do druku oraz reguły `@media print` w `styles.css`.

- [ ] 5. **NFC i reguły Firestore**
  - [ ] 5.1. Dodać opcjonalny zapis URL strony na tag NFC za pomocą portów Web NFC.
  - [ ] 5.2. Zaktualizować `firestore.rules`, aby chronić ofertę w ramach profilu publicznego.

- [ ] 6. **Testy i walidacja końcowa**
  - [ ] 6.1. Uruchomić testy jednostkowe Elm (`make elm_test`).
  - [ ] 6.2. Uruchomiть testy reguł Firestore (`make rules_test`).
  - [ ] 6.3. Napisać i uruchomić testy E2E w Playwright dla zarządzania ofertą, generowania QR i druku etykiet.
  - [ ] 6.4. Zweryfikować poprawność OpenSpec (`make test_openspec`).
