# Change: Wsparcie oferty pasieki i materiałów promocyjnych z QR/NFC

## Why
Pszczelarze promujący swoją pasiekę potrzebują prostego sposobu prezentacji oferty (np. dostępnych miodów, matek, kontaktu) oraz przygotowania materiałów promocyjnych — kodu QR i etykiety — prowadzących do publicznej strony pasieki `/{slug}`. Nie potrzebują przy tym rozbudowanego sklepu, koszyka ani płatności. Obecna publiczna strona pasieki opisuje treść w Markdown, ale nie ma strukturalnej oferty ani gotowych narzędzi do druku.

## What Changes
- Rozszerzenie publicznego profilu pasieki o sekcję „Oferta” z listą pozycji (`offerItems`) i opcjonalną notatką w Markdown (`offerNoteMarkdown`), bez tworzenia osobnej strony oferty.
- Dodanie edytora oferty w ustawieniach profilu publicznego: dodawanie, edycja, usuwanie, zmiana kolejności, przełącznik dostępności i podgląd.
- Renderowanie oferty na istniejącej publicznej stronie pasieki: pozycje dostępne najpierw, niedostępne oznaczone, sekcja ukryta, gdy brak pozycji; bez ujawniania adresu e-mail.
- Generowanie kodu QR do publicznej strony pasieki lokalnie (pakiet `qrcode` przez port JS, bez zewnętrznej usługi), z pobieraniem PNG/SVG i kopiowaniem linku.
- Widok etykiety do druku (A4) z nazwą pasieki, kodem QR, adresem URL i opcjonalnym telefonem.
- Zapis adresu publicznej strony na tag NFC przez istniejące narzędzia NFC pasieczyska (zależność od `apiary-nfc-link`).
- Zachowanie spójności z ekosystemem BeeLog (Elm MVU, Cloud Firestore, `dark:`, i18n PL/EN, testy `make test_openspec`, `make elm_test`, `make e2e_test`, `make rules_test`).

## Decisions

### Zależność i zakres
- Zmiana **zależy** od `apiary-public-page-and-directory`. Oferta jest sekcją istniejącej publicznej strony pasieki `/{slug}`, a nie osobną stroną, route'em ani duplikatem renderowania profilu.
- Pola oferty są częścią tego samego dokumentu profilu publicznego, który wprowadza `apiary-public-page-and-directory` (rekomendowany kontrakt: `publicProfiles/{uid}`). Ta zmiana nie tworzy nowej kolekcji ani nie powiela logiki publikacji, adresu, zdjęcia i Markdown.
- Nie wprowadzamy koszyka, zamówień, płatności, stanów magazynowych ani kont użytkowników-skupujących. Oferta jest wyłącznie informacyjna.
- Kontakt do oferty reuse'uje istniejące pola profilu publicznego: opcjonalny telefon i adres. Adres e-mail nigdy nie jest renderowany na publicznej stronie ani w materiałach promocyjnych.

### Model danych
- `offerItems : List OfferItem`, maksymalnie **20** pozycji.
- `OfferItem`:
  - `id : String` — stabilny identyfikator generowany lokalnie (np. `offer-{timestamp}-{random}`), niezmienny przy edycji i zmianie kolejności;
  - `name : String` — wymagane, przycinane, 1–80 znaków;
  - `description : String` — opcjonalne, maksymalnie 300 znaków, tylko tekst (bez HTML);
  - `priceText : String` — opcjonalne, maksymalnie 60 znaków, dowolny tekst (np. „45 zł/kg”, „od 30 zł”, „na zapytanie”); brak pola ceny liczbowanej;
  - `available : Bool` — domyślnie `true`.
- `offerNoteMarkdown : String` — opcjonalne, maksymalnie 2000 znaków; renderowane tym samym bezpiecznym rendererem Markdown co treść profilu (bez surowego HTML, linki tylko `http(s)`/`mailto`/względne).
- Kolejność pozycji w tablicy `offerItems` jest kolejnością prezentacji. Reorder zapisuje nową kolejność tablicy.
- Pola oferty są zapisywane razem z profilem publicznym; brak pól oznacza pustą ofertę (kompatybilność wsteczna).
- Oferta jest widoczna publicznie tylko wtedy, gdy profil jest opublikowany (`published == true`). Publikacja profilu jest warunkiem koniecznym, ale oferta nie wymaga osobnego przełącznika publikacji.

### Ustawienia i walidacja
- Edytor oferty znajduje się w sekcji ustawień publicznego profilu pasieki, obok treści Markdown, zdjęcia, adresu i telefonu.
- Dostępne akcje: „Dodaj pozycję”, edycja inline lub w modalu, „Usuń” z potwierdzeniem, „W górę”/„W dół” (lub drag-and-drop zgodny z istniejącym wzorcem kolejności), przełącznik „Dostępne”, podgląd oferty.
- Przekroczenie limitu 20 pozycji blokuje dodanie kolejnej i pokazuje komunikat.
- Puste `name` blokuje zapis. Przekroczenie limitów długości pokazuje licznik znaków, blokuje zapis i wyświetla komunikat; treści nie przycinamy po cichu.
- Próba zapisu oferty, gdy profil nie jest opublikowany, jest dozwolona (szkic), ale podgląd publiczny pokazuje informację „Profil nie jest opublikowany — oferta nie jest widoczna publicznie”.
- Zmiany oferty nie mogą usuwać ani nadpisywać treści Markdown, zdjęcia, adresu i telefonu profilu.

### Publiczna strona pasieki
- Sekcja „Oferta” pojawia się na `/{slug}` tylko wtedy, gdy `offerItems` nie jest puste lub `offerNoteMarkdown` nie jest puste.
- Pozycje dostępne (`available == true`) są renderowane przed niedostępnymi; w obrębie grupy zachowana jest kolejność z profilu.
- Pozycja niedostępna jest oznaczona etykietą „Chwilowo niedostępne” (lub tłumaczeniem EN) i wizualnie wyciszona, ale nadal widoczna.
- Każda pozycja pokazuje nazwę, opcjonalny opis i opcjonalny `priceText`. Brak ceny nie powoduje pustego miejsca ani „0 zł”.
- Sekcja nie zawiera adresu e-mail, danych administratora, identyfikatorów Firestore ani informacji o dostępności magazynowej.
- Renderowanie jest responsywne, czytelne w `dark:` i przetłumaczone PL/EN; nie zmienia istniejącego układu profilu poza dodaniem sekcji.

### QR, link i materiały promocyjne
- Kod QR koduje **dokładnie** publiczny adres strony: `origin + '/' + slug`, bez fragmentu `#`, bez parametrów śledzących i bez końcowego ukośnika (np. `https://beelog.app/moja-pasieka`).
- Generowanie odbywa się lokalnie w przeglądarce przez pakiet npm `qrcode` uruchamiany w JS i eksponowany do Elma portem (np. `jsGenerateQr`). **Nie** używamy zewnętrznego serwisu QR, obrazka z API ani zapytań sieciowych.
- Interfejs udostępnia: podgląd QR, „Kopiuj link”, „Pobierz PNG”, „Pobierz SVG”, „Drukuj etykietę”.
- Pobierane pliki mają nazwy `qr-{slug}.png` i `qr-{slug}.svg`; PNG ma rozmiar co najmniej 512×512 px i margines (quiet zone), SVG jest wektorowy.
- Etykieta do druku jest widokiem w aplikacji z arkuszem A4 i regułami `@media print`: nazwa pasieki, kod QR, pełny adres URL jako tekst, opcjonalny telefon. Adres e-mail jest wykluczony. Elementy nawigacji aplikacji są ukrywane podczas druku.
- Druk korzysta z `window.print()`; nie generujemy PDF po stronie serwera ani nie dodajemy biblioteki PDF.
- Jeżeli profil nie jest opublikowany albo brakuje `slug`, akcje QR są nieaktywne z komunikatem „Opublikuj profil i ustaw adres strony, aby wygenerować kod QR.”.
- Zapis adresu publicznej strony na tag NFC używa portów i stylizacji z `apiary-nfc-link`; jest opcjonalny i dostępny tylko przy wsparciu Web NFC. Gdy zmiana `apiary-nfc-link` nie jest jeszcze wdrożona, przycisk NFC jest ukryty, a pozostałe funkcje działają.

### Prywatność i bezpieczeństwo
- Publicznie czytelne są wyłącznie dane opublikowanego profilu: nazwa, slug, Markdown, zdjęcie, adres, telefon, oferta. E-mail, `uid` i inne pola użytkownika pozostają prywatne.
- Telefon jest opcjonalny; jego brak ukrywa wiersz kontaktu w ofercie i etykiecie.
- Odpublikowanie profilu natychmiast ukrywa ofertę, QR i etykietę po stronie publicznej; wygenerowany wcześniej kod QR prowadzi do strony bez oferty lub do stanu „profil niedostępny”, zależnie od zachowania public page change.
- Reguły Firestore: zapis oferty tylko właściciel profilu; publiczny odczyt tylko opublikowanego profilu. Bez zmian reguł nie wolno udostępniać całego dokumentu użytkownika.
- Renderer Markdown musi escapować HTML i blokować schematy inne niż `http`, `https`, `mailto` i linki względne.

### Testy
- Testy jednostkowe Elm: walidacja limitu 20 pozycji, wymagane `name`, limity długości, reorder, grupowanie dostępnych przed niedostępnymi, budowa payloadu QR (`origin + '/' + slug`), ukrywanie sekcji przy pustej ofercie, brak e-maila w modelu publicznym.
- Testy E2E: dodanie pozycji, edycja, usunięcie, reorder, przełączenie dostępności, podgląd, publikacja/odpublikowanie, generowanie QR, pobranie PNG/SVG, kopiowanie linku, widok etykiety i wywołanie druku (z mockiem `window.print`).
- Testy reguł Firestore: właściciel zapisuje ofertę, obcy użytkownik nie może; publiczny odczyt działa tylko dla opublikowanego profilu.
- Testy wizualne/komponentowe: `dark:`, PL/EN, układ mobilny, czytelność etykiety A4.
- Testy nie wymagają prawdziwego aparatu ani Web NFC; brak wsparcia NFC jest pokryty osobnym scenariuszem.

## Impact
- Affected specs: `apiary-offer-and-promo-materials` (nowa zdolność), `apiary-public-page-and-directory` (sekcja oferty i profil publiczny), `nfc-and-data` (zapis URL strony na tag NFC), `ui-theme-colors` (spójność `dark:`).
- Affected code: profil publiczny i jego ustawienia, `frontend/src/Views/*` dla strony publicznej, `frontend/src/Main.elm`, `frontend/src/index.js` (port QR i NFC), `frontend/src/I18n.elm`, `frontend/src/Types/*`, `frontend/src/Ui/Components.elm`, `firestore.rules`, testy `frontend/tests/*`, `e2e/*`, `scripts/firestore-rules-test.mjs`.
- Nowa zależność npm: `qrcode` (runtime). Brak zależności do map, PDF i zewnętrznych usług QR.
- Ryzyko: jakość generowanego QR na małych etykietach — mitygowane minimalnym rozmiarem, quiet zone i podglądem wydruku.
- Ryzyko: rozjazd z kontraktem `apiary-public-page-and-directory` — mitygowane zasadą „jedna sekcja w istniejącym profilu, bez duplikowania renderowania”.

## Pytania i odpowiedzi

Brak otwartych pytań; decyzje są zapisane w sekcji „Potwierdzone decyzje”.
