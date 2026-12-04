# Notatki i pytania — oferta pasieki i materiały promocyjne

## Potwierdzone decyzje

- Oferta jest **sekcją** istniejącej publicznej strony pasieki `/{slug}`, nie osobną stroną. Zmiana zależy od `apiary-public-page-and-directory` i nie powiela renderowania profilu.
- Pola oferty trafiają do tego samego dokumentu profilu publicznego co treść Markdown, zdjęcie, adres i telefon (`publicProfiles/{uid}`).
- Model: `offerItems` (maks. 20) z polami `id`, `name`, `description`, `priceText`, `available` oraz `offerNoteMarkdown` (maks. 2000 znaków).
- `priceText` jest dowolnym tekstem (np. „45 zł/kg”, „na zapytanie”); brak pola liczbowego ani walidacji walutowej.
- Brak koszyka, zamówień, płatności i stanów magazynowych.
- Kolejność tablicy `offerItems` jest kolejnością prezentacji; reorder zapisuje nową kolejność.
- Publicznie: dostępne pozycje przed niedostępnymi, niedostępne oznaczone i wyciszone, sekcja ukryta przy pustej ofercie, e-mail nigdy nie jest renderowany.
- QR koduje dokładnie `origin + '/' + slug` (bez `#`, parametrów i końcowego ukośnika), generowany lokalnie przez npm `qrcode` i port JS.
- Pobieranie PNG (min. 512×512 px, quiet zone) i SVG; nazwy `qr-{slug}.png` / `qr-{slug}.svg`.
- Etykieta A4: nazwa pasieki, QR, pełny URL, opcjonalny telefon; druk przez `window.print()` i `@media print`; bez PDF i bez biblioteki wydruku.
- Zapis URL na NFC reuses `apiary-nfc-link` (porty + `ui-btn-nfc`); opcjonalny, ukryty bez Web NFC.
- Odpublikowanie profilu ukrywa ofertę, QR i etykietę.
- **Kontrakt profilu publicznego:** Potwierdzono użycie `publicProfiles/{uid}` z polami `slug`, `published`, `markdown`, `photoUrl`, `address`, `phone`, `offerItems`, `offerNoteMarkdown`, `updatedAt`.
- **Sezonowość oferty:** Poza zakresem MVP; dostępność sterowana ręcznym przełącznikiem.
- **Adres na etykiecie:** Wykluczony w MVP ze względów prywatności (tylko nazwa, QR, URL i telefon).
- **Podgląd oferty:** Dokładny render współdzielonego komponentu publicznego.
- **Web Share API:** Poza zakresem MVP; kopiowanie linku do schowka jest wystarczające.

## Rozstrzygnięcie pytań

Brak otwartych pytań; decyzje są zapisane w sekcji „Potwierdzone decyzje”.

## Notatki implementacyjne

- Zależność npm: dodać `qrcode` do `package.json` (runtime). Sprawdzić rozmiar bundle i czy Vite poprawnie obsługuje import w `index.js`.
- Porty: np. `jsGenerateQr : { text : String, format : String, size : Int } -> Cmd msg` i `qrGenerated : (Value -> msg) -> Sub msg`; wynik zawiera `dataUrl` dla PNG i `svg` dla SVG. Generowanie nie może blokować UI — rozważyć asynchroniczne wywołanie i stan ładowania.
- Payload QR budować w Elm jako czystą funkcję (`publicPageUrl origin slug`), aby testować jednostkowo bez JS. JS otrzymuje gotowy string.
- Renderer Markdown: użyć tego samego, który wprowadza `apiary-public-page-and-directory`; nie dodawać drugiego parsera. Upewnić się, że surowy HTML jest escapowany.
- Publiczny odczyt: reguły muszą pozwalać na `get`/`list` tylko pól opublikowanego profilu. Firestore nie umożliwia ograniczenia pól w regułach — dlatego dokument publiczny nie może zawierać e-maila ani danych prywatnych. Jeśli profil publiczny współdzieli dokument z ustawieniami użytkownika, trzeba rozdzielić dokumenty.
- Miejsce UI: sekcja w ustawieniach profilu publicznego; sprawdzić, gdzie `apiary-public-page-and-directory` planuje sekcję (prawdopodobnie `Settings.elm`).
- Druk: dodać klasę/atrybut widoku etykiety i reguły `@media print` w `styles.css`; upewnić się, że `dark:` nie psuje wydruku (wymusić czarne na białym).
- Testy E2E pobierania: Playwright `page.waitForEvent('download')`; dla `window.print` podmienić funkcję przez `page.addInitScript`.
- Testy reguł: dodać przypadki publicznego odczytu opublikowanego i nieopublikowanego profilu oraz zapisu oferty przez właściciela/obcego.
