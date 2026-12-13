# Proposal: Udostępnianie pasieczysk między użytkownikami

## Why
Pszczelarze współpracujący przy prowadzeniu pasieki (np. rodzina, pomocnicy lub wspólnicy) potrzebują możliwości udostępniania wybranych pasieczysk innym użytkownikom BeeLog, tak aby każda upoważniona osoba mogła pracować na tych samych danych bez dzielenia jednego konta Google. Obecnie dostęp jest ograniczony wyłącznie do `adminId` pasieczyska, a reguły Firestore nie przewidują współpracy.

Udostępnienie pasieczyska ma dawać zaproszonej osobie **prawo edycji wszystkich uli i ulików, które wskazują to pasieczysko przez pole `apiaryId`**, wraz z ich podkolekcjami (np. notatkami). Nie kopiujemy danych i nie tworzymy drugiego zestawu dokumentów: wszyscy pracują na tych samych ulach, ulikach i notatkach.

## What Changes
- Rozszerzenie dokumentu `pasieczyska/{apiaryId}` o pola `memberEmails` (lista znormalizowanych adresów e-mail) i `memberRoles` (mapa e-mail → rola); brak nowej kolekcji, brak nowego indeksu, brak migracji.
- Wprowadzenie ról: właściciel (`adminId`), edytor (`editor`) i podglądający (`viewer`), z domyślną rolą `editor`.
- Rozszerzenie reguł bezpieczeństwa Firestore o odczyt ról z dokumentu pasieczyska (`memberRoles[request.auth.token.email.lower()]`) i o role-based access dla pasieczyska, uli, ulików i podkolekcji uli.
- Odkrywanie udostępnionych pasieczysk przez zapytanie `where('memberEmails', 'array-contains', email)` na kolekcji `pasieczyska`, bez `orderBy` i bez nowego indeksu; scalanie z pasieczyskami właściciela po `id`.
- Dodanie sekcji **Udostępnij** w ustawieniach pasieczyska, widocznej wyłącznie dla właściciela: dodawanie, zmiana roli i usuwanie współpracowników.
- Walidacja zaproszeń: normalizacja e-maila, poprawność adresu, brak zaproszenia samego siebie, brak duplikatów, limit 10 współpracowników, dozwolone role.
- Udostępnienie adresu, który nie ma jeszcze konta: dostęp zaczyna działać przy jego następnym logowaniu (bez wysyłki e-maili).
- Spójność z allowlistą logowania: zaproszenie adresu spoza allowlisty jest blokowane w UI, gdy adres da się zweryfikować, a zawsze pokazywany jest komunikat o wymogu wpisania go na listę; dostęp do danych egzekwuje brama logowania i brak automatycznego dopisywania do allowlisty.
- Zachowanie spójności z architekturą BeeLog (Elm MVU, Cloud Firestore, `dark:`, i18n PL/EN, testy `make test_openspec`, `make elm_test`, `make e2e_test`, `make rules_test`).

## Decisions
1. **Model danych (decyzja grill-me 2026-12-12):** współpracownicy są przechowywani w dokumencie pasieczyska:
   - `memberEmails: array<string>` — znormalizowane adresy (`trim` + małe litery), bez właściciela, maks. 10 pozycji;
   - `memberRoles: map<string, "editor" | "viewer">` — klucze równe `memberEmails`, wartości to role.
   Właściciel pozostaje w `adminId`. Brak podkolekcji `collaborators`, brak nowej kolekcji i brak migracji: brakujące pola są traktowane jak pusta lista i pusta mapa.
2. **Dlaczego pola zamiast podkolekcji:** dzięki nim reguły nadal wykonują **jeden `get()` dokumentu pasieczyska** na operację (tyle samo co dziś, bez dodatkowego opóźnienia dla właścicieli), lista współpracowników przychodzi razem z dokumentem pasieczyska (zero dodatkowych odczytów), a odkrywanie działa na automatycznym indeksie pola tablicowego. Podkolekcja wymagałaby dodatkowego `get()` w regułach przy każdej operacji, N odczytów przy otwarciu ustawień i indeksu collection group.
3. **Role i uprawnienia:** właściciel ma pełny dostęp, w tym usunięcie pasieczyska i zarządzanie współpracownikami. `editor` ma prawo odczytu i zapisu treści pasieczyska (nazwa), **wszystkich uli i ulików powiązanych przez `apiaryId`** oraz ich podkolekcji (notatki, historia); nie może usunąć pasieczyska, zmienić jego typu ani `adminId`, zarządzać współpracownikami ani zmieniać kolejności listy właściciela. `viewer` ma wyłącznie prawo odczytu. Domyślna rola nowego współpracownika to `editor` — czyli zaproszenie domyślnie daje edycję wszystkich uli i ulików pasieczyska.
4. **Reguły Firestore:** helpery `roleFromData`, `canReadData`, `canEditData`, `memberRole`, `canReadApiary` i `canEditApiary` sprawdzają role na dokumencie pasieczyska. Operacje na dokumencie pasieczyska korzystają z `resource.data`/`request.resource.data` bez `get()` (także lista pasieczysk właściciela nie zyskuje dodatkowych odczytów), a operacje na ulach i podkolekcjach wykonują co najwyżej jeden `get()` dokumentu pasieczyska. `canReadApiary` dopuszcza właściciela oraz role `editor`/`viewer`; `canEditApiary` dopuszcza właściciela oraz `editor`. Gdy `request.auth.token.email` jest `null`, dostęp współpracownika jest odmawiany bez błędu porównania. `adminId` jest niezmienny, a pola członkostwa może zmieniać wyłącznie właściciel (plus walidowana operacja opuszczenia pasieczyska przez samego współpracownika).
5. **Zakres reguł:** reguły obejmują dokument pasieczyska, kolekcję `hives` (ule i uliki weselne) oraz `hives/{hiveId}/{allSubcollections=**}` (notatki, historia). `viewer` nie może zapisywać; osoba postronna nie może czytać.
6. **Odkrywanie udostępnionych pasieczysk:** zapytanie `where('memberEmails', 'array-contains', znormalizowanyEmail)` na kolekcji `pasieczyska`, **bez `orderBy`** (sortowanie po `order` w JS), więc nie jest potrzebny nowy indeks w `firestore.indexes.json`. Wyniki są scalane z pasieczyskami właściciela po `id` (bez duplikatów) i dostają rolę `owner`/`editor`/`viewer`. Listener udostępnionych pasieczysk jest zakładany tylko dla zalogowanego użytkownika z adresem e-mail; brak udostępnień oznacza jedno zapytanie indeksowe zwracające pusty wynik (bez odczytów dokumentów pasieczysk).
7. **Wydajność odczytu pasieczysk:** udostępnione pasieczyska korzystają z tych samych zapisanych liczników podsumowania (`hiveCount`, `ulikCount`, `frameTypeCounts`). Aplikacja nie pobiera uli/ulików dla udostępnionego pasieczyska, jeżeli liczniki są obecne; nie tworzy też dodatkowych listenerów per ul. Zapytanie o udostępnienia nie zawiera `orderBy`, więc nie wymaga indeksu złożonego.
8. **Interfejs:** sekcja **Udostępnij** w ustawieniach pasieczyska jest widoczna wyłącznie dla właściciela. Zawiera listę współpracowników z adresem i rolą, formularz dodawania z wyborem roli, zmianę roli i usuwanie. Współpracownik widzi wyłącznie własną rolę i zakres dostępu oraz akcję opuszczenia pasieczyska.
9. **Prywatność (świadomy kompromis, decyzja grill-me 2026-12-12):** pełna lista współpracowników nie jest pokazywana w UI osobom innym niż właściciel, ale ponieważ `memberEmails`/`memberRoles` leżą w dokumencie pasieczyska, współpracownik może technicznie odczytać te pola przez SDK. Wybrano to świadomie dla wydajności (jeden `get()` w regułach, zero dodatkowych odczytów, brak migracji) zamiast podkolekcji lub drugiego prywatnego dokumentu.
10. **Walidacja:** normalizować e-mail przez `trim` i `toLowerCase`; wymagać poprawnego formatu; odrzucać zaproszenie samego siebie (e-mail właściciela), duplikat oraz przekroczenie limitu 10 współpracowników na pasieczysko. Role ograniczone do `editor` i `viewer`. Błędy pokazywać inline w PL/EN.
11. **Zapis członkostwa:** zaproszenie, zmiana roli i usunięcie odbywają się w jednej transakcji odczytu i zapisu dokumentu pasieczyska, aby `memberEmails` i `memberRoles` pozostały spójne. Liczniki podsumowania są aktualizowane przez `increment()`, więc równoległa edycja uli przez kilku edytorów nie nadpisuje liczników.
12. **Allowlista:** przy włączonej allowliście współpraca działa wyłącznie dla adresów z `allowedEmails`. Brama logowania (`allowed-emails-login-restriction`) blokuje dostęp do danych osobie spoza listy, nawet gdyby zapis członkostwa powstał. UI zawsze ostrzega o wymogu wpisania adresu na listę, a gdy allowlista udostępnia weryfikację pojedynczego adresu (odczyt `allowedEmails/{email}`), dodatkowo blokuje zaproszenie adresu spoza listy. Zaproszenie NIE dopisuje adresu do allowlisty. Egzekwowanie allowlisty w regułach zapisu członkostwa nie jest wymagane, ponieważ reguły nie potrafią iterować tablicy adresów, a brama logowania jest wiążąca.
13. **Brak wysyłki e-maili:** zaproszenie jest widoczne jako oczekujące do momentu, gdy zaproszona osoba zaloguje się w BeeLog; wtedy zapytanie `array-contains` i reguły przyznają dostęp.
14. **Odbieranie dostępu:** usunięcie adresu z `memberEmails` i `memberRoles` natychmiast odbiera dostęp. Właściciel nie może usunąć samego siebie ani zmienić własnej roli. Współpracownik może opuścić pasieczysko, usuwając wyłącznie własny wpis (walidowane w regułach).
15. **Usuwanie konta:** przy usuwaniu konta aplikacja usuwa adres użytkownika z `memberEmails`/`memberRoles` udostępnionych mu pasieczysk (best-effort, po jednym zapisie na pasieczysko). Pasieczysko pozostaje własnością właściciela i nie jest usuwane.
16. **Testy:** testy reguł dla właściciela, edytora, podglądającego i osoby postronnej, test zapisu członkostwa i opuszczenia, test odkrywania przez `array-contains` oraz E2E przepływu zaproszenia, edycji ula/ulika przez zaproszoną osobę, zmiany roli i odebrania dostępu.

## Capabilities

### New Capabilities
- `apiary-sharing`: współdzielenie pasieczysk, role, odkrywanie i zarządzanie dostępem.

### Modified Capabilities
- `firestore-access-control`: dostęp właściciela rozszerzony o role współpracowników; zniesienie zakazu współpracy i ograniczenia listy wyłącznie do pasieczysk właściciela.

## Impact
- Affected specs: `apiary-sharing`, `firestore-access-control`.
- Affected code: `firestore.rules`, model i dekoder `Apiary` w `frontend/src/Types`, widoki listy/ustawień pasieczyska w Elm (sekcja **Udostępnij**, plakietka roli, ukrycie akcji właściciela), `frontend/src/index.js` (mapowanie ról, scalanie listy własnej i udostępnionej, transakcyjny zapis członkostwa, czyszczenie przy usuwaniu konta), i18n PL/EN, style `dark:`, testy `make elm_test`, `make rules_test`, `make e2e_test`, `make test_openspec`.
- `firestore.indexes.json` pozostaje bez zmian — brak nowego indeksu.
- Zależność: współdziała z allowlistą (`allowed-emails-login-restriction`) w zakresie blokowania zaproszeń adresów spoza listy. Nie zmienia modelu uli ani notatek.
- Poza zakresem: wysyłka e-maili, panel administracyjny, udostępnianie pojedynczych uli bez całego pasieczyska, przenoszenie własności pasieczyska, mapowanie zaproszeń po `uid`.

## Pytania i odpowiedzi

1. **Czy udostępnienie daje edycję wszystkich uli i ulików pasieczyska?** Tak. `editor` może tworzyć, edytować i usuwać ule oraz uliki, których `apiaryId` wskazuje udostępnione pasieczysko, a także ich notatki i historię. Nie może usunąć pasieczyska ani zarządzać współpracownikami.
2. **Czy edytor może zmieniać nazwę i typ pasieczyska?** Nazwę tak; typ, kolejność listy właściciela, `adminId` i usunięcie nie.
3. **Czy współpracownik może zapraszać kolejne osoby?** Nie — zarządzanie współpracownikami jest wyłącznie dla właściciela.
4. **Czy pokazywać status „aktywny/oczekujący”?** Brak pola status; UI informuje, że dostęp zacznie działać przy następnym logowaniu. Nie odczytujemy danych innych użytkowników.
5. **Czy dodać powiadomienie w aplikacji dla zaproszonego?** Poza zakresem; wymagałoby kolekcji powiadomień i reguł.
6. **Czy właściciel może przekazać własność pasieczyska?** Poza zakresem tej zmiany.
7. **Czy limit 10 dotyczy obu ról?** Tak, limit dotyczy wszystkich wpisów w `memberEmails`.
8. **Czy e-mail w tokenie może się zmienić?** Tak; po zmianie adresu w Google stary wpis przestaje działać. Właściciel musi zaprosić nowy adres. Mapowanie po `uid` odkładamy.
9. **Dlaczego nie podkolekcja `collaborators`?** Dodawałaby `get()` w regułach przy każdej operacji, N odczytów w ustawieniach i indeks collection group. Pola na dokumencie pasieczyska dają jeden `get()` (jak dziś), zero dodatkowych odczytów i brak migracji. Ceną jest techniczna możliwość odczytu listy przez współpracownika (patrz decyzja 9).
10. **Czy reguły egzekwują allowlistę przy zapisie członkostwa?** Nie, bo reguły nie iterują tablicy adresów. Wiążąca jest brama logowania allowlisty; UI blokuje adresy spoza listy, gdy potrafi je zweryfikować.

Rozstrzygnięcia: udostępnienie domyślnie daje rolę `editor` i edycję wszystkich uli/ulików pasieczyska; właściciel jako jedyny zarządza listą; UI informuje, że dostęp działa od następnego logowania; brak wysyłki e-maili; limit 10 walidowany w UI i sprawdzany w regułach; zmiana adresu wymaga ponownego zaproszenia.
