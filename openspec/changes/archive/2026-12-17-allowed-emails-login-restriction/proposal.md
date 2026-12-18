# Proposal: Ograniczenie logowania tylko do dozwolonych adresów e-mail (allowlist)

## Why
Podczas testów, zamkniętych wdrożeń lub kontrolowanego udostępniania aplikacji BeeLog (PWA w Elm MVU + Firebase Auth + Cloud Firestore) konieczne jest ograniczenie dostępu do części wymagającej logowania wyłącznie do użytkowników z listy dozwolonych adresów e-mail (*allowlist*), przy jednoczesnym zachowaniu publicznego dostępu do widoków niewymagających logowania (np. `/nazwa_pasieki` oraz „Nasze pasieki”).

## What Changes
- Allowlista w Cloud Firestore: kolekcja `allowedEmails/{znormalizowanyEmail}` (istnienie dokumentu = dostęp) oraz dokument `config/accessControl` z polem `enabled` i adresem kontaktowym administratora `admin`.
- Zarządzanie listą wyłącznie ręcznie w konsoli Firebase — bez panelu admina i bez automatycznego dopisywania przy udostępnianiu pasieczysk.
- Egzekwowanie allowlisty w `firestore.rules` dla wszystkich kolekcji z danymi chronionymi, niezależnie od UI.
- Ekran „Brak dostępu” w Elm z adresem e-mail i przyciskiem wylogowania; brak ładowania chronionych danych dla kont spoza listy.
- Zachowanie pełnego działania widoków publicznych bez logowania oraz spójności z trybem jasnym i ciemnym (`dark:`) i testami (`make test_openspec`, `make elm_test`, `make e2e_test`).
- Zakres ograniczony do Cloud Firestore i UI — bez Cloud Storage, Cloud Functions i analityki.

## Decisions
1. **Źródło prawdy:** Cloud Firestore, kolekcja `allowedEmails` z dokumentem per adres e-mail (identyfikator = znormalizowany e-mail).
2. **Zarządzanie:** wyłącznie ręczna edycja w konsoli Firebase; brak panelu admina i brak skryptu CLI.
3. **Zachowanie awaryjne:** `enabled == false` → dostęp dla wszystkich zalogowanych; `enabled == true` + pusta lista lub brak dokumentu użytkownika → blokada (fail-closed). Fail-open wyłącznie przy jawnie wyłączonej allowliście.
   **Brak lub niepoprawny `config/accessControl`** → jawny błąd konfiguracji: reguły odmawiają dostępu, a UI pokazuje odrębny ekran błędu konfiguracji (nie fail-open i nie fałszywa pusta lista).
4. **Istniejące konta:** brak grandfatheringu — obecni użytkownicy również muszą znaleźć się na liście przed włączeniem allowlisty.
5. **Weryfikacja e-maila:** Google Sign-In jest jedyną metodą logowania i jest traktowany jako zaufany; nie wymagamy dodatkowego sprawdzania `email_verified`.
6. **Udostępnianie pasieczysk:** tylko adresy z allowlisty mogą otrzymać udostępnienie; osoba spoza listy musi zostać najpierw ręcznie dopisana w konsoli.
7. **Zakres egzekwowania:** wyłącznie Cloud Firestore + warstwa Elm; bez Storage, Functions i analityki.
8. **UX:** osobny ekran „Brak dostępu” z e-mailem i wylogowaniem, bez wczytywania danych.
9. **Publiczne widoki:** niezależne od allowlisty; wdrożenie allowlisty nie wymaga wcześniejszego wdrożenia publicznych stron.
10. **Środowiska:** jeden projekt Firebase (`beelog-4ec14`), jedna lista i ręcznie przełączane `enabled`.
11. **Detekcja w UI:** klient odczytuje `config/accessControl` oraz wyłącznie własny dokument `allowedEmails`, dzięki czemu nie widzi całej listy.
12. **Brak konfiguracji:** brak dokumentu `config/accessControl` lub niepoprawne `enabled` to jawny błąd konfiguracji — reguły blokują dostęp, a UI pokazuje osobny ekran błędu (nie mylić z ekranem „Brak dostępu”).
13. **Kontakt administratora:** adres kontaktowy jest przechowywany w `config/accessControl.admin` (string). Ekran „Brak dostępu” wyświetla komunikat „Nie masz dostępu do aplikacji, z prośbą o dostęp napisz do {admin}”. Gdy pole `admin` jest puste lub brakuje go, ekran pokazuje wersję ogólną z prośbą o kontakt z administratorem.

## Capabilities

### New Capabilities
- `allowed-emails-login-restriction`: access control for authenticated users through a Firestore email allowlist.

### Modified Capabilities
- None.

## Impact
- Affected specs: `allowed-emails-login-restriction`
- Affected code: przepływ autoryzacji w Elm i warstwie Firebase Auth (JS/ports), ekran „Brak dostępu” (`dark:`), reguły bezpieczeństwa `firestore.rules`, konfiguracja kolekcji `allowedEmails` i `config/accessControl`, testy `make test_openspec`, `make elm_test`, `make e2e_test`.
- Wymagana migracja operacyjna: przed włączeniem `enabled` należy ręcznie dodać do `allowedEmails` wszystkie adresy, które mają zachować dostęp.

## Pytania i odpowiedzi

Brak otwartych pytań. Decyzje potrzebne do wdrożenia są już zapisane w sekcji „Decisions” tej propozycji.
