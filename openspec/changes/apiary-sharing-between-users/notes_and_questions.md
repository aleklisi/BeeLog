# Notatki i pytania — udostępnianie pasieczysk między użytkownikami

## Decyzje (potwierdzone)

- **Model:** `pasieczyska/{apiaryId}/collaborators/{normalizedEmail}`; id = znormalizowany e-mail (`trim` + `toLowerCase`); pola `email`, `role`, `addedAt`, `addedBy`.
- **Role:** właściciel (`adminId`) — pełny dostęp; `editor` — odczyt/zapis uli, ulików, notatek i treści pasieczyska, bez usuwania pasieczyska i bez zarządzania współpracownikami; `viewer` — tylko odczyt. Domyślnie `editor`.
- **Limit:** maksymalnie 10 współpracowników na pasieczysko; właściciel nie jest współpracownikiem.
- **Reguły:** helpery `isCollaborator(apiaryId)` i `canEditApiary(apiaryId)`; porównanie z `request.auth.token.email.lower()`; obsługa `email == null`; stosować do pasieczyska, `hives` i podkolekcji.
- **Odkrywanie:** collection group query po `collaborators` z filtrem `email == mójEmail`; wymagany indeks collection group; scalać z własnymi pasieczyskami bez duplikatów.
- **Alternatywa odrzucona:** tablica e-maili na dokumencie pasieczyska — brak wygodnych ról i reguł per osoba.
- **UI:** sekcja **Udostępnij** tylko dla właściciela; lista, dodawanie, zmiana roli, usuwanie; współpracownik widzi tylko swoją rolę.
- **Walidacja:** poprawny e-mail, normalizacja, brak self, brak duplikatu, limit 10, komunikaty inline PL/EN.
- **Allowlista:** przy `enabled == true` tylko adresy z `allowedEmails`; egzekwowane w regułach; brak auto-dopisywania.
- **Brak e-maili:** żadnej wysyłki; dostęp przy następnym logowaniu.
- **Prywatność:** pełna lista tylko dla właściciela; współpracownik czyta wyłącznie własny dokument.
- **Odbieranie dostępu:** natychmiast po usunięciu dokumentu; właściciel nie usuwa siebie; współpracownik może opuścić pasieczysko (usunąć własny dokument).
- **Usuwanie konta:** best-effort usunięcie dokumentów współpracy; pasieczysko zostaje u właściciela.

## Rozstrzygnięte pytania

1. **Czy edytor może zmieniać nazwę i typ pasieczyska?** Decyzja: edytor może edytować treść pasieczyska, ale nie jego usunięcie ani współpracowników. Zakres „treści" (nazwa, typ, kolejność) warto doprecyzować w implementacji; rekomendacja: nazwa i kolejność tak, zmiana typu i usunięcie nie.
2. **Czy współpracownik może zapraszać kolejne osoby?** Nie — zarządzanie współpracownikami jest wyłącznie dla właściciela.
3. **Czy pokazywać status „aktywny/oczekujący”?** Brak pola status; UI może pokazać „dostęp przy następnym logowaniu". Nie wiadomo, czy dana osoba ma konto, bez odczytu `users` innych osób (niedozwolone). Zostawiamy informację tekstową.
4. **Czy dodać powiadomienie w aplikacji dla zaproszonego?** Poza zakresem; wymagałoby kolekcji powiadomień i reguł. Do rozważenia później.
5. **Czy właściciel może przekazać własność pasieczyska?** Poza zakresem tej zmiany.
6. **Czy limit 10 dotyczy też przyszłych ról?** Tak, limit dotyczy wszystkich dokumentów współpracy.
7. **Czy e-mail w tokenie może się zmienić?** Tak; po zmianie adresu w Google stary dokument współpracy przestaje działać. Właściciel musi zaprosić nowy adres. Opcjonalne mapowanie po `uid` odkładamy.

Rozstrzygnięcia: edytor może zmienić nazwę i kolejność, ale nie typ pasieczyska, jego własność ani współpracowników. Właściciel jako jedyny zaprasza i zarządza rolami. UI informuje, że dostęp zacznie działać przy następnym logowaniu; nie pokazuje statusu konta i nie wysyła powiadomień. Limit 10 jest walidowany w UI/JS w MVP; równoległe zaproszenia mogą wymagać osobnej zmiany modelu z licznikiem transakcyjnym. Zmiana adresu wymaga ponownego zaproszenia.

## Uwagi implementacyjne

- **Reguły — szkic helperów:**
  - `function normalizedEmail() { return request.auth != null && request.auth.token.email != null ? request.auth.token.email.lower() : null; }`
  - `function collaboratorDoc(apiaryId) { return get(/databases/$(database)/documents/pasieczyska/$(apiaryId)/collaborators/$(normalizedEmail())).data; }`
  - `function isCollaborator(apiaryId) { return normalizedEmail() != null && exists(/databases/$(database)/documents/pasieczyska/$(apiaryId)/collaborators/$(normalizedEmail())); }`
  - `function collaboratorRole(apiaryId) { return collaboratorDoc(apiaryId).role; }`
  - `function canEditApiary(apiaryId) { return isOwner(apiaryId) || (isCollaborator(apiaryId) && collaboratorRole(apiaryId) == 'editor'); }`
  - `isOwner(apiaryId)` = `request.auth != null && get(pasieczyska/$(apiaryId)).data.adminId == request.auth.uid`.
- **Reguły `collaborators`:** `read` dla właściciela lub gdy `email == normalizedEmail()`; `create`/`update` tylko właściciel; `delete` właściciel lub `email == normalizedEmail()` (opuszczenie). Przy allowliście dodać warunek `!accessControlEnabled() || exists(allowedEmails/$(email))`.
- **Limit 10:** egzekwowany w UI i warstwie JS (walidacja przed zapisem). Reguły Firestore nie potrafią tanio zliczyć dokumentów podkolekcji; jeśli limit ma być wymuszany także po stronie reguł, należy dodać `collaboratorCount` do dokumentu pasieczyska i aktualizować go transakcyjnie. Do rozstrzygnięcia przy implementacji.
- **Uwaga na `get()`:** reguły dla `hives` już używają `get()` po `apiaryId`. Zmiana `database-schema-optimization-and-load-testing` docelowo denormalizuje `adminId`/`ownerUid` na dokumenty dzieci, co pozwoli ograniczyć `get()`. Do czasu wdrożenia można zostać przy `get()`.
- **Zapytanie collection group w JS:** `query(collectionGroup(db, 'collaborators'), where('email', '==', normalizedEmail))`; z każdego wyniku `doc.ref.parent.parent.id` daje `apiaryId`. Następnie pobrać pasieczyska (np. `getDoc` lub `where(documentId(), 'in', ...)` w partiach po 10).
- **Indeks:** dodać do `firestore.indexes.json` wpis `collectionGroup: "collaborators"`, `queryScope: "COLLECTION_GROUP"`, pole `email ASC`. Bez tego zapytanie zwróci błąd braku indeksu.
- **Scalanie list:** oznaczyć źródło (`owned` / `shared`) i rolę; sortować według istniejącej kolejności użytkownika; nie duplikować pasieczysk, których użytkownik jest właścicielem.
- **UI:** właściciel ma pełną sekcję; edytor/podglądający widzą tylko plakietkę roli. Dodać potwierdzenie usunięcia i informację o natychmiastowej utracie dostępu.
- **E2E:** rozszerzyć `window.__E2E__` o `collaborators` i `sharedApiaries`, aby testować przepływ bez prawdziwego Auth. Pamiętać o normalizacji e-maili w stanie testowym.
- **Allowlista:** klient nie może odczytać cudzych `allowedEmails`; sprawdzenie w UI może być tylko best-effort (np. gdy znany jest stan allowlisty), a wiążące jest regułami. Nie auto-dodawać.
- **Testy:** `make rules_test` dla macierzy ról, `make elm_test` dla dekoderów/listy, `make e2e_test` dla przepływu. Nie uruchamiać runnerów bezpośrednio.
