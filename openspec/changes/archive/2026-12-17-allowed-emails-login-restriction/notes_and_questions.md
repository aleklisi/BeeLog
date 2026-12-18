# Notatki i pytania — allowlist logowania

## Decyzje (potwierdzone)

- **Źródło prawdy:** Cloud Firestore — kolekcja `allowedEmails/{znormalizowanyEmail}`; istnienie dokumentu oznacza dostęp.
- **Konfiguracja:** dokument `config/accessControl` z polem `enabled: boolean` oraz polem `admin: string` z adresem kontaktowym administratora.
- **Zarządzanie:** wyłącznie ręcznie w konsoli Firebase. Brak panelu admina, brak skryptu CLI.
- **Zachowanie awaryjne:** `enabled == false` → wpuszczaj wszystkich zalogowanych; `enabled == true` + pusta lista / brak dokumentu użytkownika → blokada. Fail-open tylko przy jawnym wyłączeniu.
- **Brak lub niepoprawny config:** jawny błąd konfiguracji — reguły blokują, UI pokazuje osobny ekran błędu konfiguracji (nie „Brak dostępu”, nie fail-open, nie fałszywa pusta lista).
- **Istniejące konta:** bez grandfatheringu — muszą być dopisane do listy przed włączeniem.
- **Weryfikacja e-maila:** Google Sign-In traktowany jako zaufany; bez wymogu `email_verified`.
- **Udostępnianie pasieczysk:** tylko adresy z allowlisty; brak auto-dopisywania przy udostępnianiu.
- **Zakres:** tylko Cloud Firestore + Elm; bez Storage, Functions i analityki.
- **UX:** osobny ekran „Brak dostępu” z e-mailem, przyciskiem wylogowania i komunikatem „Nie masz dostępu do aplikacji, z prośbą o dostęp napisz do {admin}” (adres z `config/accessControl.admin`); brak ładowania danych.
- **Publiczne widoki:** niezależne od allowlisty; nie czekamy na change publicznych stron.
- **Środowiska:** jeden projekt Firebase, jedna lista, ręcznie przełączane `enabled`.
- **Detekcja w UI:** klient czyta `config/accessControl` i wyłącznie własny dokument `allowedEmails`; nie widzi całej listy.
- **Break-glass:** NIE dodajemy stałego UID administratora. Przy błędzie konfiguracji wystarczy jawny ekran błędu i naprawa w konsoli.
- **Zmiana e-maila:** allowlista pozostaje kluczowana e-mailem; zmiana adresu w Google wymaga ręcznej aktualizacji listy. Opcjonalne mapowanie `uid` odkładamy.
- **Normalizacja:** tylko małe litery i `trim`; bez normalizacji kropek i aliasów `+`.
- **Testy E2E:** flaga w stanie `__E2E__` (np. `allowlist: { enabled, emails }`) pozwalająca symulować dostęp, blokadę i błąd konfiguracji bez prawdziwego Auth.
- **Publiczne reguły:** przyszłe reguły publicznych stron NIE korzystają z `isAllowed()`.

## Checklista migracji przed włączeniem

1. Zebrać e-maile wszystkich kont, które mają zachować dostęp.
2. Dodać dokumenty w `allowedEmails` (małe litery, `trim`).
3. Utworzyć `config/accessControl` z `enabled: true` i `admin` (adres kontaktowy administratora).
4. Zalogować się kontem z listy i sprawdzić dostęp oraz brak dostępu dla konta spoza listy.
5. Sprawdzić działanie widoków publicznych bez logowania.
6. W razie problemu ustawić `enabled: false` i poprawić konfigurację.

## Uwagi implementacyjne

- Reguły: helper `isAllowed()` wymagający `request.auth != null`, istnienia `config/accessControl` oraz (`enabled == false` albo `exists(/databases/$(database)/documents/allowedEmails/$(request.auth.token.email.lower()))`); dodać `&& isAllowed()` do każdej reguły chronionych kolekcji.
- `request.auth.token.email` może być `null` — zabezpieczyć warunek.
- `allowedEmails`: `allow read` tylko dla własnego dokumentu (`request.auth.token.email.lower() == emailId`), `allow write: if false`.
- `config/accessControl`: `allow read` dla zalogowanych, `allow write: if false`.
- Klient nie może odczytać cudzych dokumentów allowlisty.
- Przy braku `config/accessControl` reguły muszą odmawiać dostępu, a klient musi odróżnić ten stan od `enabled == true` z pustą listą i od `enabled == false`.
- Klient odczytuje `config/accessControl` (w tym `admin`) i wyłącznie własny dokument `allowedEmails/{email.trim.lower}`; reguły zezwalają na odczyt `config/accessControl` każdemu zalogowanemu i własnego dokumentu allowlisty, zapisy zawsze odmawiają.

## Przegląd Grill me (2026-12-17)

- **Zachowanie produktu i UX:** potwierdzono trzy rozróżnialne stany po zalogowaniu — dozwolony, „Brak dostępu” oraz błąd konfiguracji; ekran „Brak dostępu” zawiera dokładny komunikat z `config/accessControl.admin`, e-mail konta i wylogowanie. Widoki publiczne pozostają niezależne od allowlisty.
- **Model danych i Firestore:** `allowedEmails/{znormalizowanyEmail}` (istnienie = dostęp), `config/accessControl` z `enabled: bool` i `admin: string`; brak/niepoprawny `enabled` = fail-closed i błąd konfiguracji.
- **Uprawnienia i bezpieczeństwo:** `isAllowed()` w regułach obejmuje wszystkie chronione kolekcje i podkolekcje uli; klient nie może pisać do `allowedEmails` ani `config/accessControl` i nie odczytuje cudzych wpisów.
- **Przypadki brzegowe:** pusta lista przy `enabled == true` blokuje wszystkich; jawne `enabled == false` wpuszcza zalogowanych; zmiana konfiguracji działa po odświeżeniu/ponownym logowaniu; brak `admin` daje ogólny komunikat kontaktu z administratorem.
- **Tryb ciemny i dostępność:** ekrany korzystają z `model.darkMode` oraz klas `dark:`; przyciski mają czytelne test-id i są dostępne z klawiatury.
- **Wydajność i koszt:** klient wykonuje maksymalnie 2 odczyty (`config/accessControl` oraz własny `allowedEmails/{email}`) przy włączonej allowliście i 1 przy wyłączonej; reguły nie odpytują całej kolekcji.
- **Testy:** pokryto `make rules_test` (brak/zły config, pusta lista, dozwolony/odmowa, odczyt własnego wpisu, zakaz zapisu, wyłączona allowlista, publiczne odczyty), `make elm_test` (stany i tłumaczenia) oraz `make e2e_test` (dozwolony, odmowa, pusta lista, wyłączona, brak/zły config, naprawa po odświeżeniu, tryb ciemny, widoki publiczne).
- **Otwarte pytania:** brak pytań blokujących.
