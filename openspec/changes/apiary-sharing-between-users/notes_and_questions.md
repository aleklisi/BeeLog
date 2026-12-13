# Notatki i pytania — udostępnianie pasieczysk między użytkownikami

## Decyzje (potwierdzone)

- **Model (grill-me 2026-12-12):** członkostwo w dokumencie `pasieczyska/{apiaryId}`: `memberEmails` (array znormalizowanych adresów, bez właściciela, maks. 10) + `memberRoles` (mapa adres → `editor`/`viewer`). Brak podkolekcji, nowej kolekcji, indeksu i migracji; brak pól = brak współpracowników.
- **Udostępnienie = edycja całej pasieki:** rola `editor` daje odczyt i zapis wszystkich uli i ulików, których `apiaryId` wskazuje pasieczysko, oraz notatek/historii. Dane nie są kopiowane.
- **Role:** właściciel (`adminId`) — pełny dostęp; `editor` — treść pasieczyska (nazwa), ule, uliki, notatki, historia; bez usuwania pasieczyska, zmiany typu, `adminId`, kolejności listy właściciela i zarządzania współpracownikami; `viewer` — tylko odczyt. Domyślnie `editor`.
- **Limit:** maksymalnie 10 adresów w `memberEmails`; właściciel nie jest wpisywany.
- **Reguły:** helpery `memberRole(apiaryId)`, `canReadApiary(apiaryId)`, `canEditApiary(apiaryId)`; porównanie z `request.auth.token.email.lower()`; obsługa `email == null`; **jeden `get()` dokumentu pasieczyska na operację** (tyle samo co dziś). `adminId` niezmienny; edytor ograniczony przez `affectedKeys().hasOnly([...])`.
- **Odkrywanie:** `where('memberEmails', 'array-contains', email)` na `pasieczyska`, **bez `orderBy`**, sortowanie po `order` w JS; brak nowego indeksu w `firestore.indexes.json`. Scalanie z pasieczyskami właściciela po `id`, bez duplikatów, z rolą.
- **Zapis członkostwa:** jedna transakcja dla zaproszenia/zmiany roli/usunięcia, aby `memberEmails` i `memberRoles` były spójne; liczniki podsumowania przez `increment()`.
- **UI:** sekcja **Udostępnij** tylko dla właściciela; lista, dodawanie, zmiana roli, usuwanie; współpracownik widzi tylko własną rolę i akcję opuszczenia; ukryte akcje właściciela; plakietka roli na liście.
- **Walidacja:** poprawny e-mail, normalizacja `trim` + `toLowerCase`, brak self, brak duplikatu, limit 10, role tylko `editor`/`viewer`, komunikaty inline PL/EN.
- **Allowlista:** UI blokuje adres spoza `allowedEmails`, gdy może go zweryfikować; wiążąca jest brama logowania allowlisty; brak auto-dopisywania i brak zmian w `config/accessControl`. Reguły zapisu członkostwa nie iterują tablicy adresów — świadome ograniczenie.
- **Prywatność (grill-me 2026-12-12):** UI pokazuje pełną listę tylko właścicielowi, ale `memberEmails`/`memberRoles` są technicznie czytelne dla współpracownika przez SDK. Wybrano to świadomie zamiast podkolekcji/drugiego dokumentu, żeby utrzymać jeden `get()` i zero dodatkowych odczytów.
- **Odbieranie dostępu:** natychmiast po usunięciu wpisu; właściciel nie usuwa siebie; współpracownik może opuścić pasieczysko wyłącznie przez usunięcie własnego wpisu (walidowane w regułach).
- **Usuwanie konta:** best-effort usunięcie własnego adresu z udostępnionych pasieczysk; pasieczysko zostaje u właściciela.

## Ustalenia grill-me 2026-12-12 (obszary)

- **Zachowanie produktu i przepływ:** właściciel zaprasza adres; zaproszony widzi pasieczysko po zalogowaniu i może edytować wszystkie ule/uliki pasieczyska. Zaproszenie nie wymaga, by adres miał już konto. Decyzje: udostępnienie daje edycję (rola `editor`), nie tylko podgląd.
- **Model danych i Firestore:** pola na dokumencie pasieczyska zamiast podkolekcji; brak migracji; dokument rośnie o ≤ ~1 KiB; limit 10.
- **Uprawnienia i bezpieczeństwo:** `adminId` niezmienny; pola członkostwa tylko właściciel (plus self-leave); `email == null` odmawia; allowlista egzekwowana bramą logowania.
- **Przypadki brzegowe i błędy:** zduplikowany adres w innej wielkości liter, adres właściciela, jedenasty wpis, niepoprawny format, brak indeksu, brak liczników podsumowania, edytowana pasieka bez liczników, próba usunięcia innego członka.
- **Offline/PWA/mobile/dark:** brak nowych zależności; UI korzysta z istniejących komponentów i klas `dark:`; zapytanie `array-contains` działa w trybie offline na cache tak jak obecne zapytanie o pasieczyska.
- **Wydajność i koszt:** porównanie wariantów w `design.md` (tabela). Wariant wybrany: 1 `get()` na operację, 0 dodatkowych odczytów w ustawieniach, 0 nowych indeksów, przy braku udostępnień jedno zapytanie indeksowe zwracające pusty wynik (bez odczytów dokumentów pasieczysk).
- **Testy i kryteria akceptacji:** macierz właściciel/edytor/podglądający/postronny, zapis członkostwa, self-leave, odkrywanie, E2E edycji ula i ulika przez zaproszoną osobę; walidacja `make test_openspec`.

## Rozstrzygnięte pytania

1. **Czy udostępnienie daje edycję wszystkich uli i ulików?** Tak. Rola `editor` obejmuje wszystkie dokumenty w `hives` z pasującym `apiaryId` oraz ich podkolekcje.
2. **Czy edytor może zmieniać nazwę i typ pasieczyska?** Nazwę tak; typ, `adminId`, kolejność listy właściciela i usunięcie nie.
3. **Czy współpracownik może zapraszać kolejne osoby?** Nie — tylko właściciel.
4. **Czy pokazywać status „aktywny/oczekujący”?** Brak statusu; UI mówi o dostępie od następnego logowania. Nie odczytujemy danych innych użytkowników.
5. **Czy dodać powiadomienie w aplikacji?** Poza zakresem.
6. **Czy właściciel może przekazać własność?** Poza zakresem.
7. **Czy limit 10 dotyczy obu ról?** Tak.
8. **Czy e-mail w tokenie może się zmienić?** Tak; wymaga ponownego zaproszenia nowego adresu. Mapowanie po `uid` poza zakresem.
9. **Czy rola `viewer` zostaje?** Tak, zachowana dla zgodności z wcześniejszymi ustaleniami i scenariuszem E2E NEW-24; domyślne zaproszenie to `editor`.
10. **Dlaczego nie podkolekcja?** Dodatkowy `get()` w regułach przy każdej operacji, N odczytów w ustawieniach i indeks collection group. Pola na dokumencie eliminują cały ten narzut.

## Otwarte pytania (nieblokujące)

1. **Weryfikacja allowlisty przez UI** — właściciel: zespół `allowed-emails-login-restriction`; wpływ: komunikat w formularzu zaproszenia; blokada: nie, bo dostęp i tak egzekwuje brama logowania. Potrzebne będzie zezwolenie na pojedynczy `get` `allowedEmails/{email}` dla zalogowanego właściciela albo pozostawienie wyłącznie komunikatu opartego na bramie logowania.
2. **Widoczność adresów współpracowników w SDK** — właściciel: product/security; wpływ: prywatność danych w dokumencie; blokada: nie, decyzja podjęta świadomie 2026-12-12. Jeśli prywatność stanie się wymogiem, trzeba wrócić do drugiego prywatnego dokumentu dostępu (koszt: backfill i spójność).
3. **Zachowanie edytora przy usuwaniu konta** — właściciel: implementacja; wpływ: best-effort czyszczenie wpisów; blokada: nie. Reguły muszą dopuścić self-leave także wtedy, gdy konto jest w trakcie usuwania.

## Uwagi implementacyjne

- **Reguły — szkic helperów:**
  - `function normalizedEmail() { return request.auth != null && request.auth.token.email != null ? request.auth.token.email.lower() : null; }`
  - `function apiaryData(apiaryId) { return get(/databases/$(database)/documents/pasieczyska/$(apiaryId)).data; }`
  - `function isOwnerData(data) { return request.auth != null && data.adminId == request.auth.uid; }`
  - `function roleFromData(data) { let email = normalizedEmail(); let roles = data.get('memberRoles', {}); return email != null && email in roles ? roles[email] : null; }`
  - `function canReadData(data) { return isOwnerData(data) || roleFromData(data) in ['editor', 'viewer']; }`
  - `function canEditData(data) { return isOwnerData(data) || roleFromData(data) == 'editor'; }`
  - `function canReadApiary(apiaryId) { return canReadData(apiaryData(apiaryId)); }`
  - `function canEditApiary(apiaryId) { return canEditData(apiaryData(apiaryId)); }`
- **Reguły `pasieczyska`:** `read` = `canReadData(resource.data)`; `create` = zalogowany, `adminId == uid`, puste pola członkostwa; `update` = `adminId` bez zmian i (`isOwnerData(resource.data)` albo `canEditData(resource.data)` z `affectedKeys().hasOnly(['name','hiveCount','ulikCount','ulikStateCounts','frameTypeCounts','summaryVersion','updatedAt'])` i bez zmian pól członkostwa); `delete` = `isOwnerData(resource.data)`. Osobna gałąź `update` dla self-leave: `affectedKeys().hasOnly(['memberEmails','memberRoles'])`, usunięty dokładnie własny adres, reszta bez zmian.
- **Walidacja członkostwa w regułach:** `memberEmails.size() <= 10`, `!(normalizedEmail() in memberEmails)`, `memberEmails.toSet().size() == memberEmails.size()`, `memberRoles.keys().hasOnly(memberEmails) && memberRoles.keys().hasAll(memberEmails)`, każda wartość roli w `['editor','viewer']` (mapę można sprawdzić przez `memberRoles.values().hasOnly(['editor','viewer'])`).
- **Reguły `hives`:** `create`/`delete` = `canEditApiary(request/resource.data.apiaryId)`; `read` = `canReadApiary(resource.data.apiaryId)`; `update` = `canEditApiary` po obu stronach; `adminId` tworzonego ula równe `adminId` pasieczyska i niezmienne. Podkolekcje: `get(hives/$(hiveId)).data.apiaryId` + `canReadApiary`/`canEditApiary`.
- **Zapytanie collection w JS:** `query(collection(db, 'pasieczyska'), where('memberEmails', 'array-contains', normalizedEmail))`; bez `orderBy`. Wyniki są pełnymi dokumentami pasieczysk (1 odczyt każdy), więc nie trzeba ich dociągać przez `getDoc`.
- **Scalanie list:** w JS trzymać osobno `ownedApiaries` i `sharedApiaries`; publikować po każdej zmianie listę połączoną, deduplikowaną po `id` (własne wygrywa) i posortowaną po `order`. `role` liczyć jako `owner`, `memberRoles[email]` lub brak dostępu.
- **Liczniki:** udostępnione pasieczyska z `hiveCount`/`ulikCount`/`frameTypeCounts` nie wywołują `fetchChildrenForApiary`. `persistSummary` pomijać dla `viewer` i dla braku prawa edycji, żeby nie generować permission-denied.
- **Kolejność listy:** `jsSaveApiaryOrders` wysyła tylko pasieczyska z `role == 'owner'`; wspólne pasieczyska przyjmują `order` właściciela.
- **UI:** sekcja **Udostępnij** w istniejącym modalu edycji pasieczyska (widoczna dla `role == 'owner'`); plakietka roli na karcie pasieczyska; ukrycie usuwania/zmiany typu/kolejności dla współpracowników; akcja „Opuść pasieczysko” dla współpracownika.
- **E2E:** rozszerzyć `window.__E2E__` o `memberEmails`, `memberRoles` i drugi `uid`/e-mail; scenariusz musi edytować ul towarowy i ulik weselny jako zaproszony edytor. Pamiętać o normalizacji e-maili w stanie testowym.
- **Allowlista:** klient nie może odczytać cudzych `allowedEmails`; sprawdzenie w UI jest best-effort, a wiążąca jest brama logowania. Nie auto-dodawać adresów.
- **Testy:** `make rules_test` dla macierzy ról i zapisu członkostwa, `make elm_test` dla dekoderów/walidacji, `make e2e_test` dla przepływu, `make test_openspec` dla walidacji specyfikacji. Nie uruchamiać runnerów bezpośrednio.
