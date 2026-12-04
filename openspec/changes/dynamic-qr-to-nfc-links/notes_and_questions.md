# Notatki i pytania — dynamiczne kody QR mapowane do linków NFC

## Potwierdzone decyzje

- Krótki adres jest path-based: `origin + '/q/' + code`, bez fragmentu `#`; Firebase Hosting rewrite do `index.html` obsługuje odświeżenie i bezpośrednie wejście.
- `index.js` rozpoznaje `/q/{code}` przed inicjalizacją Elm, odczytuje mapowanie i robi `history.replaceState` na `targetPath`. Dla celu `#...` trzeba użyć `'/' + targetPath`, inaczej przeglądarka rozwiąże względny URL jako `/q/{code}#...`. `replaceState`, nie `pushState`, aby „wstecz” wracało do strony sprzed skanu.
- Kolekcja: `qrMappings/{code}`. Pola: `code`, `ownerUid`, `targetType`, `targetId`, `targetPath`, `active`, `createdAt`, `updatedAt`.
- `targetType`: `hive`, `ulik`, `breedingFrame`, `apiary`, `publicProfile`.
- `targetPath` to wyłącznie wewnętrzna, kanoniczna ścieżka: `#hive/{apiaryId}/{hiveId}`, `#ulik/{apiaryId}/{ulikId}`, `#breeding-frame/{frameId}`, `#apiary/{apiaryId}`, `/{slug}`. Odrzucamy wszystko inne (ochrona przed open redirect).
- Dla `publicProfile`: `targetId` = `slug` (nie uid), `targetPath` = `/{slug}`.
- Kod: domyślnie 7 znaków, alfabet Crockford base32 bez `0/O/1/I/L/U`, `crypto.getRandomValues`, zakres 6–8. Kolizja przez nieudane utworzenie dokumentu, maks. 5 prób.
- Kod jest niezmienny przy zmianie celu, dezaktywacji i reaktywacji.
- Publiczny `get` tylko dla `active == true`; publiczny `list` zabroniony. Właściciel może listować swoje mapowania (także nieaktywne).
- Zmiana celu aktualizuje tylko `targetType`, `targetId`, `targetPath`, `updatedAt`; `code`, `ownerUid`, `createdAt` są niezmienne.
- Dezaktywacja ustawia `active = false`; nie usuwamy dokumentu w MVP (opcjonalne trwałe usunięcie tylko z potwierdzeniem).
- UI: sekcja „Kod QR” w ustawieniach u, ulika, ramki hodowlanej, pasieczyska i publicznego profilu; generowanie, podgląd, kopiowanie, PNG/SVG, zmiana celu, dezaktywacja.
- Wspólne narzędzie QR pochodzi z `apiary-offer-and-promo-materials`; jeśli go brak, wydzielamy je w tej zmianie zamiast duplikować.
- Brak backendu, Cloud Functions i zewnętrznych serwisów QR. Brak klienckiego rate limitingu — świadome ograniczenie MVP.

## Pytania otwarte

1. **Czy domyślny kod ma mieć 7 czy 8 znaków?** Decyzja MVP: 7 (ok. 35 bitów entropii). 8 znaków zwiększa bezpieczeństwo, ale wydłuża adres i kod QR. Do potwierdzenia, jeśli pojawią się wymagania compliance.
2. **Czy „usuń mapowanie” ma być dostępne w MVP?** Rekomendacja: nie — tylko dezaktywacja, aby nie mylić użytkowników i zachować możliwość reaktywacji. Trwałe usunięcie można dodać później z wyraźnym ostrzeżeniem.
3. **Czy zmiana celu ma pozwalać na dowolny typ zasobu, czy tylko ten sam typ?** Rekomendacja: dowolny zasób właściciela (np. z ula na pasieczysko), bo to główna wartość dynamicznego QR. Do potwierdzenia UX.
4. **Czy publiczne mapowanie powinno ujawniać `targetType`?** Obecnie tak — jest potrzebne do nawigacji i nie zawiera danych osobowych. Ujawnia jednak rodzaj zasobu. Jeśli to problem, można zastąpić `targetPath` jedną nieprzezroczystą ścieżką i rozwiązywać typ po stronie klienta.
5. **Czy mapa ma działać w deploymentach z subpath (np. GitHub Pages)?** Obecnie zakładamy origin + `/q/`. Jeśli aplikacja będzie hostowana pod prefiksem, trzeba uwzględnić `import.meta.env.BASE_URL` w budowie adresu i w routingu. Do potwierdzenia dla `per-client-deployment-and-aliases`.
6. **Czy potrzebny jest licznik skanów?** Poza zakresem; wymagałby zapisu przy każdym odczycie i budziłby wątpliwości prywatnościowe. Nie dodajemy.

## Notatki implementacyjne

- Routing w `frontend/src/index.js`:
  - przed `Elm.Main.init` sprawdzić `window.location.pathname`;
  - dla `/q/{code}` **nie** inicjalizować od razu widoku z pustym `initialHash`; najpierw odczytać mapowanie, potem ustawić docelowy adres i zainicjalizować Elm z właściwym `initialHash` (lub wyemitować `hashChanged` po inicie);
  - dla celu `/{slug}` oddać sterowanie routerowi publicznemu z `apiary-public-page-and-directory`;
  - dla celu `#...` ustawić `history.replaceState(null, '', targetPath)` i wysłać `hashChanged`.
- Uwaga: `history.replaceState` nie wywołuje `hashchange`. Trzeba jawnie wywołać `app.ports.hashChanged.send(...)` lub dispatchnąć `HashChangeEvent`, inaczej Elm nie zareaguje.
- Firestore rules (szkic):
  - `allow get: if resource.data.active == true || (request.auth != null && resource.data.ownerUid == request.auth.uid);`
  - `allow list: if request.auth != null && resource.data.ownerUid == request.auth.uid;`
  - `allow create: if request.auth != null && request.resource.data.ownerUid == request.auth.uid;`
  - `allow update, delete: if request.auth != null && resource.data.ownerUid == request.auth.uid;`
  - przy update dodać warunki niezmienności `code` i `ownerUid`.
- Walidacja `targetPath` w regułach: Firestore Rules nie mają pełnych regexów, ale `matches()` obsługuje RE2. Można sprawdzić prefiksy `#hive/`, `#ulik/`, `#breeding-frame/`, `#apiary/` oraz ścieżkę publiczną. Jeśli reguły staną się zbyt skomplikowane, walidować w kliencie i dodatkowo w przyszłej funkcji serwerowej.
- Generowanie kodu: `crypto.getRandomValues(new Uint8Array(7))` i mapowanie modulo na 30-znakowy alfabet. Aby uniknąć modulo bias, odrzucać wartości >= 240 (30 × 8) i losować ponownie; przy 7 znakach daje to ok. 34 bity entropii.
- UI: sprawdzić istniejące wzorce sekcji ustawień w `frontend/src/Views/HiveDetail.elm`, `UlikDetail.elm`, `QueenRearingResources.elm`, `ApiaryList.elm`; użyć `Ui.actionButton Ui.Secondary` dla akcji QR i `Ui.Nfc` tylko dla akcji NFC.
- Nie logować kodów w analityce; jeśli potrzebne zdarzenie, logować tylko fakt „qr_generated” bez kodu i celu.
- Rozwiązywanie powinno mieć limit czasu (np. 8 s) na `getDoc`; po przekroczeniu pokazać błąd sieci i „Spróbuj ponownie”, zamiast trzymać użytkownika na pustym ekranie.
- Testy E2E: bez aparatu — wejście na `/q/{code}`; dla zmiany celu wygenerować kod, zmienić cel w UI, ponownie wejść na ten sam `/q/{code}`.
- Testy reguł: dodać `qrMappings` do `scripts/firestore-rules-test.mjs`; pamiętać, że test publicznego `get` nie może używać `list`.
