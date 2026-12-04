# Notatki i pytania — allowlist logowania

## Decyzje (potwierdzone)

- **Źródło prawdy:** Cloud Firestore — kolekcja `allowedEmails/{znormalizowanyEmail}`; istnienie dokumentu oznacza dostęp.
- **Konfiguracja:** dokument `config/accessControl` z polem `enabled: boolean`.
- **Zarządzanie:** wyłącznie ręcznie w konsoli Firebase. Brak panelu admina, brak skryptu CLI.
- **Zachowanie awaryjne:** `enabled == false` → wpuszczaj wszystkich zalogowanych; `enabled == true` + pusta lista / brak dokumentu użytkownika → blokada. Fail-open tylko przy jawnym wyłączeniu.
- **Brak lub niepoprawny config:** jawny błąd konfiguracji — reguły blokują, UI pokazuje osobny ekran błędu konfiguracji (nie „Brak dostępu”, nie fail-open, nie fałszywa pusta lista).
- **Istniejące konta:** bez grandfatheringu — muszą być dopisane do listy przed włączeniem.
- **Weryfikacja e-maila:** Google Sign-In traktowany jako zaufany; bez wymogu `email_verified`.
- **Udostępnianie pasieczysk:** tylko adresy z allowlisty; brak auto-dopisywania przy udostępnianiu.
- **Zakres:** tylko Cloud Firestore + Elm; bez Storage, Functions i analityki.
- **UX:** osobny ekran „Brak dostępu” z e-mailem i wylogowaniem; brak ładowania danych.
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
3. Utworzyć `config/accessControl` z `enabled: true`.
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
