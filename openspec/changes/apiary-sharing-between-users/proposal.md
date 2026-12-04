# Change: Udostępnianie pasieczysk między użytkownikami

## Why
Pszczelarze współpracujący przy prowadzeniu pasieki (np. rodzina, pomocnicy lub wspólnicy) potrzebują możliwości udostępniania wybranych pasieczysk innym użytkownikom BeeLog, tak aby każda upoważniona osoba mogła pracować na tych samych danych bez dzielenia jednego konta Google. Obecnie dostęp jest ograniczony wyłącznie do `adminId` pasieczyska, a reguły Firestore nie przewidują współpracy.

## What Changes
- Dodanie podkolekcji `pasieczyska/{apiaryId}/collaborators/{normalizedEmail}` przechowującej współpracowników wraz z rolą.
- Wprowadzenie ról: właściciel (`adminId`), edytor (`editor`) i podglądający (`viewer`), z domyślną rolą `editor`.
- Rozszerzenie reguł bezpieczeństwa Firestore o sprawdzanie współpracownika po znormalizowanym adresie e-mail z tokenu (`request.auth.token.email.lower()`).
- Dodanie odkrywania udostępnionych pasieczysk przez zapytanie collection group po `collaborators` oraz wymaganego indeksu w `firestore.indexes.json`.
- Dodanie sekcji **Udostępnij** w ustawieniach pasieczyska, widocznej wyłącznie dla właściciela: dodawanie, zmiana roli i usuwanie współpracowników.
- Walidacja zaproszeń: normalizacja e-maila, poprawność adresu, brak zaproszenia samego siebie, brak duplikatów, limit 10 współpracowników.
- Integracja z allowlistą logowania: przy włączonej allowliście zapraszać można wyłącznie adresy z listy, bez automatycznego dopisywania.
- Brak wysyłki e-maili — dostęp jest przyznawany przy następnym logowaniu zaproszonej osoby.
- Zachowanie spójności z architekturą BeeLog (Elm MVU, Cloud Firestore, `dark:`, i18n PL/EN, testy `make test_openspec`, `make elm_test`, `make e2e_test`, `make rules_test`).

## Decisions
1. **Model:** współpracownicy są przechowywani w podkolekcji `pasieczyska/{apiaryId}/collaborators/{normalizedEmail}`. Identyfikatorem dokumentu jest znormalizowany adres e-mail (małe litery, `trim`), co eliminuje duplikaty i pozwala regułom porównywać go bezpośrednio z tokenem.
2. **Pola dokumentu współpracownika:** `email` (string, równy id), `role` (`"editor"` lub `"viewer"`), `addedAt` (Timestamp), `addedBy` (uid właściciela). Brak pola `status` — dostęp wynika z istnienia dokumentu i jest aktywny przy następnym logowaniu.
3. **Role i uprawnienia:** właściciel (`adminId`) ma pełny dostęp, w tym usunięcie pasieczyska i zarządzanie współpracownikami. `editor` może czytać i zapisywać ule, uliki, notatki i treść pasieczyska, ale nie może usunąć pasieczyska ani zarządzać współpracownikami. `viewer` ma dostęp tylko do odczytu. Domyślna rola przy zaproszeniu to `editor`.
4. **Reguły Firestore:** dodać helpery `isCollaborator(apiaryId)` i `canEditApiary(apiaryId)`; `isCollaborator` sprawdza istnienie `collaborators/{request.auth.token.email.lower()}`, a `canEditApiary` dopuszcza właściciela lub współpracownika z rolą `editor`. Helpery stosować do pasieczyska, uli (`hives`) i ich podkolekcji oraz innych danych powiązanych z pasieczyskiem. Zabezpieczyć `request.auth.token.email == null`.
5. **Odkrywanie udostępnionych pasieczysk:** użyć zapytania collection group `collaborators` z filtrem `email == mojZnormalizowanyEmail`. Wymagany indeks collection group w `firestore.indexes.json`. Alternatywę (tablica e-maili na dokumencie pasieczyska) odrzucono, ponieważ nie pozwala wygodnie modelować ról ani reguł per osoba. Wyniki scalać z pasieczyskami, których użytkownik jest właścicielem, bez duplikatów.
6. **Interfejs:** sekcja **Udostępnij** w ustawieniach pasieczyska jest widoczna wyłącznie dla właściciela. Zawiera listę współpracowników z rolami, formularz dodawania, zmianę roli i usuwanie. Współpracownicy nie widzą listy innych współpracowników.
7. **Walidacja:** normalizować e-mail przez `trim` i `toLowerCase`; wymagać poprawnego formatu; odrzucać zaproszenie samego siebie (e-mail właściciela), duplikat oraz przekroczenie limitu 10 współpracowników na pasieczysko. Błędy pokazywać inline w PL/EN.
8. **Allowlista:** jeśli allowlista logowania jest włączona, zaprosić można wyłącznie adres znajdujący się w `allowedEmails`. Sprawdzenie odbywa się po stronie reguł (i opcjonalnie UI), a zaproszenie NIE dopisuje adresu do allowlisty automatycznie. Osoba spoza listy musi zostać najpierw ręcznie dodana w konsoli Firebase.
9. **Brak wysyłki e-maili:** zmiana nie integruje się z żadną usługą e-mail. Zaproszenie jest widoczne jako oczekujące do momentu, gdy zaproszona osoba zaloguje się w BeeLog; wtedy reguły przyznają dostęp na podstawie jej adresu e-mail.
10. **Prywatność:** tylko właściciel może odczytać pełną listę współpracowników. Współpracownik może odczytać wyłącznie własny dokument współpracy (potrzebny do zapytania collection group i ewentualnego opuszczenia pasieczyska).
11. **Odbieranie dostępu:** usunięcie dokumentu współpracownika natychmiast odbiera dostęp. Właściciel nie może usunąć samego siebie ani zmienić własnej roli. Współpracownik może usunąć wyłącznie własny dokument (opuszczenie pasieczyska).
12. **Usuwanie konta:** przy usuwaniu konta aplikacja podejmuje best-effort usunięcie dokumentów współpracy, w których e-mail użytkownika jest identyfikatorem. Udostępnione pasieczysko pozostaje własnością właściciela i nie jest usuwane.
13. **Testy:** testy reguł dla właściciela, edytora, podglądającego i osoby postronnej; testy odkrywania przez collection group; test E2E przepływu zaproszenia, zmiany roli i odebrania dostępu.

## Impact
- Affected specs: `apiary-sharing`
- Affected code: model i widoki ustawień pasieczyska w Elm, `frontend/src/index.js` (ładowanie pasieczysk właściciela i udostępnionych, zapytanie collection group, operacje na współpracownikach), `src/firebase.js`, `firestore.rules`, `firestore.indexes.json`, `firestore-rules-test.mjs`, style `dark:`, i18n, testy `make test_openspec`, `make elm_test`, `make e2e_test`, `make rules_test`.
- Zależność: współdziała z allowlistą (`allowed-emails-login-restriction`) oraz ze zmianą schematu (`database-schema-optimization-and-load-testing`) w zakresie denormalizacji pól dostępu.
- Poza zakresem: wysyłka e-maili, panel administracyjny, udostępnianie pojedynczych uli, przenoszenie własności pasieczyska.
