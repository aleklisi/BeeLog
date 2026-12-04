# Notatki i pytania — oferta pasieki i materiały promocyjne

## Potwierdzone decyzje

- Oferta jest **sekcją** istniejącej publicznej strony pasieki `/{slug}`, nie osobną stroną. Zmiana zależy od `apiary-public-page-and-directory` i nie powiela renderowania profilu.
- Pola oferty trafiają do tego samego dokumentu profilu publicznego co treść Markdown, zdjęcie, adres i telefon (rekomendacja: `publicProfiles/{uid}`). Nie tworzymy nowej kolekcji.
- Model: `offerItems` (maks. 20) z polami `id`, `name`, `description`, `priceText`, `available` oraz `offerNoteMarkdown` (maks. 2000 znaków).
- `priceText` jest dowolnym tekstem (np. „45 zł/kg”, „na zapytanie”); nie ma pola liczbowego ani walidacji walutowej.
- Brak koszyka, zamówień, płatności i stanów magazynowych.
- Kolejność tablicy `offerItems` jest kolejnością prezentacji; reorder zapisuje nową kolejność.
- Publicznie: dostępne pozycje przed niedostępnymi, niedostępne oznaczone i wyciszone, sekcja ukryta przy pustej ofercie, e-mail nigdy nie jest renderowany.
- QR koduje dokładnie `origin + '/' + slug` (bez `#`, parametrów i końcowego ukośnika), generowany lokalnie przez npm `qrcode` i port JS. Zakaz zewnętrznych serwisów QR.
- Pobieranie PNG (min. 512×512 px, quiet zone) i SVG; nazwy `qr-{slug}.png` / `qr-{slug}.svg`.
- Etykieta A4: nazwa pasieki, QR, pełny URL, opcjonalny telefon; druk przez `window.print()` i `@media print`; bez PDF i bez biblioteki wydruku.
- Zapis URL na NFC reuses `apiary-nfc-link` (porty + `ui-btn-nfc`); opcjonalny, ukryty bez Web NFC.
- Odpublikowanie profilu ukrywa ofertę, QR i etykietę.

## Pytania otwarte

1. **Dokładny kontrakt dokumentu profilu publicznego.** Rekomendacja to `publicProfiles/{uid}` z polami `slug`, `published`, `markdown`, `photoUrl`, `address`, `phone`, `offerItems`, `offerNoteMarkdown`, `updatedAt`. Jeśli `apiary-public-page-and-directory` wybierze inny dokument lub nazwy pól, oferta musi trafić do tego samego kontraktu — do potwierdzenia przy implementacji równoległej.
2. **Czy oferta ma mieć datę ważności lub sezonowość?** Poza zakresem MVP; obecnie dostępność to ręczny przełącznik. Jeśli pszczelarze będą potrzebować „miód od lipca”, można dodać później bez zmiany modelu publicznego.
3. **Czy etykieta ma zawierać adres pasieki (nie tylko telefon)?** Decyzja MVP: nie, aby nie ujawniać lokalizacji na materiale promocyjnym bez świadomej decyzji. Do potwierdzenia z właścicielami.
4. **Czy podgląd oferty ma być dokładnym renderem publicznym, czy uproszczonym?** Rekomendacja: dokładny render komponentu publicznego (bez duplikacji), aby uniknąć rozjazdu. Wymaga, by komponent publiczny był współdzielony między widokiem publicznym a podglądem.
5. **Czy potrzebny jest osobny przycisk „Udostępnij” (Web Share API)?** Poza zakresem; kopiowanie linku wystarcza. Można dodać później.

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
