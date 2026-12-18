# Notes and questions

## Przegląd Grill me (rozpoczęty 2026-12-16)

### Status
- **GOTOWE PO GRILL ME** — decyzje produktowe potwierdzone przez użytkownika (patrz „Decyzje (potwierdzone)”). `#TO_REVIEW` został zdjęty ze `spec.md`, a `make test_openspec` (strict) przechodzi: 79 passed, 0 failed. Wymagania i scenariusze są spójne w `proposal.md`, `design.md` i `spec.md`; nie zmieniano istniejących speców poza tą zmianą.

### Zweryfikowane fakty z repozytorium (AI-resolvable)
1. **Istniejące paski zakładek:** widok pasieki towarowej używa `model.commercialHiveSubView` (`CHSubViewHives`, `CHSubViewVarroa`, `CHSubViewPollen`) w `frontend/src/Types/Core.elm`, render w `frontend/src/Views/PasieczyskoTowarowe.elm`, przełączenie w `frontend/src/Update/Varroa.elm` (`ToggleVarroaSubView`). Widok trutowiska (`frontend/src/Views/Trutowisko.elm`) nie ma paska zakładek — zawsze lista ulików.
2. **Modal edycji pasieczyska:** `frontend/src/Views/Modals.elm` (`showEditApiaryModal`) zawiera nazwę, metodę warrozy (tylko nie-`trutowisko`), przełącznik poławiania + interwały (tylko nie-`trutowisko`) oraz link NFC z akcjami kopiowania/zapisu. Zapis: `SubmitUpdateApiary` w `frontend/src/Update/Apiary.elm` → `jsUpdateApiary`. Dla `trutowisko` zapisuje nazwę i niezmienione pola interwałów/poławiania.
3. **Ołówek edycji pasieczyska:** `frontend/src/Views/ApiaryList.elm:192` (`OpenEditApiaryModal`) na karcie pasieczyska.
4. **Ołówek zmiany nazwy ulika:** `frontend/src/Views/Trutowisko.elm:325` (`OpenRenameUlikModal`); dialog i zapis w `frontend/src/Update/Ulik.elm` (`OpenRenameUlikModal`, `SubmitRenameUlik`).
5. **Istniejący wzorzec stanów sesyjnych zakładek:** `Hive/DetailTabs.elm` + `Update/Hive.elm` (`SetHiveDetailTab`) dla karty ula towarowego; `collapsible-hive-settings` i `commercial-hive-detail-tabs` definiują sesyjność i reset przy ponownym otwarciu.
6. **Brak nowych pól/reguł:** zapis pasieczyska i ulika korzysta z istniejących portów i reguł; `Zbor` nie potrzebuje danych. Nie stwierdzono potrzeby zmian w `firestore.rules` ani nowych indeksów.
7. **Zgodność z `apiary-views`:** wymaganie semantycznych kolorów akcji (edycja/zmiana nazwy = dark green, usunięcie = red) nadal obowiązuje; nowa akcja zmiany nazwy w ustawieniach trutowiska musi je zachować. `ui-ux-apiary-list` opisuje ołówki w „Stan obecny (analiza)” i sugestiach, nie jako twarde wymaganie; nowa zmiana zastępuje je zakładkami.

### Niejednoznaczności, założenia i ryzyka
- **Niejednoznaczność 1 (rozwiązana):** co znaczy „Zbor” — użytkownik potwierdził placeholder bez danych i zapisu. Założenie: komunikat „Funkcja w przygotowaniu” / „Feature coming soon”; etykieta EN „Harvest” (do potwierdzenia tylko jako kosmetyka i18n, nieblokujące).
- **Niejednoznaczność 2 (rozwiązana):** co przenieść do ustawień i które ołówki usunąć — użytkownik potwierdził cały modal edycji pasieczyska oraz oba ołówki (edycja pasieczyska i zmiana nazwy ulika); zmiana nazwy ulika przeniesiona do ustawień trutowiska.
- **Niejednoznaczność 3 (rozwiązana):** zawartość ustawień trutowiska — użytkownik potwierdził nazwę/NFC + listę ulików z zmianą nazwy; bez sekcji warrozy/poławiania.
- **Założenie robocze:** szkic formularza pozostaje w pamięci sesyjnej między zakładkami; „Anuluj” odrzuca szkic; ponowne otwarcie widoku resetuje do „Ule” i czyści szkic. To zgodne z istniejącym wzorcem sesyjności zakładek, ale wymaga testu.
- **Ryzyko 1:** konflikty merge'owe z `refactor-model-by-views` (`Types/Core.elm`, `Model`, widoki) — realizować po refaktorze lub serializować.
- **Ryzyko 2:** `comprehensive-test-scenarios` i `ui-ux-improvement-all-views` mogą wymagać dopisania scenariuszy/checklisty; nie blokuje specyfikacji.
- **Ryzyko 3:** zachowanie szkicu przy przełączaniu zakładek i „Anuluj” trzeba doprecyzować testem; bez tego mogą pojawić się nieintuicyjne residuale formularza.
- **Ryzyko 4:** etykieta EN „Harvest” dla placeholdera „Zbor” jest kosmetyczna; jeśli produkt chce innej nazwy, wystarczy i18n.

### Decyzje (potwierdzone)
1. **Zakres i widoki (1A):** nowe zakładki w widoku pasieki towarowej i widoku trutowiska; pasieka towarowa dostaje „Ustawienia” + „Zbor”, trutowisko tylko „Ustawienia”; domyślna „Ule”.
2. **„Zbor” jako placeholder (2A):** bez danych/formularza/zapisu, niezależny od poławiania i warrozy; PL „Zbor”, EN „Harvest”.
3. **Cały modal edycji pasieczyska (3A):** do „Ustawień” przeniesiona pełna zawartość modala (nazwa, metoda warrozy, przełącznik poławiania + interwały, NFC, Anuluj/Zapisz); dla trutowiska bez sekcji warrozy/poławiania, z listą ulików i zmianą nazwy.
4. **Usunięcie ołówków (4A):** usunięte ✏️ edycji pasieczyska (lista pasieczysk) i ✏️ zmiany nazwy ulika (karta w trutowisku); funkcje dostępne z ustawień; pozostałe akcje bez zmian.
5. **Stan sesyjny i szkic (5A):** aktywna zakładka i szkic tylko w pamięci sesyjnej; przełączanie bez zapisu; „Anuluj” odrzuca szkic; ponowne otwarcie resetuje do „Ule” i czyści szkic.
6. **Kolejność zakładek (6A):** pasieka: „Ule”, „Monitorowanie warrozy”*, „Poławianie pyłku”*, „Ustawienia”, „Zbor”; trutowisko: „Ule”, „Ustawienia”.
7. **Walidacja i zapis (7A):** zachowanie istniejącego modala (interwały ≥ 1 tylko przy włączonym poławianiu; przy wyłączonym zachowanie wartości i brak walidacji); zapis przez istniejące ścieżki; nowych reguł nie dodaje się.

### Otwarte pytania
*(Brak pytań blokujących. Etykieta EN „Harvest” jest kosmetycznym założeniem i można ją później zmienić w i18n bez wpływu na logikę.)*

### Zakres obszarów z checklisty Grill me (ocena wstępna)
- **Zachowanie produktu i przepływ użytkownika:** opisane w `spec.md`; przełączanie zakładek, szkic, Zapisz/Anuluj, placeholder i usuwanie ołówków. Decyzje 1–7.
- **Model danych oraz Cloud Firestore:** brak nowych pól/kolekcji/indeksów/migracji; użycie istniejących `jsUpdateApiary` i zapisu zmiany nazwy ulika; `Zbor` bez zapisu. Bez zmian w `firestore.rules`.
- **Uprawnienia i bezpieczeństwo:** dziedziczone z istniejących ścieżek zapisu pasieczyska/ulika; nowych uprawnień nie dodaje się. Placeholder nie wykonuje akcji.
- **Przypadki brzegowe i stany błędów:** interwały przy włączonym/wyłączonym poławianiu, niepoprawne wartości, pusta lista ulików, NFC niewspierane, brak autoryzacji, długie nazwy, szkic niezapisany. Opisane w `design.md` i `spec.md`.
- **Offline, PWA, urządzenia mobilne i tryb ciemny (`dark:`):** brak nowych ścieżek offline; istniejące zachowanie zapisu i błędów; responsywność i `dark:` wymagane w `spec.md`.
- **Wydajność oraz koszt odczytów i zapisów:** zero nowych odczytów w normalnym przełączaniu; maksymalnie jeden istniejący zapis przy zmianie; `Zbor` bez odczytów/zapisów.
- **Testy i kryteria akceptacji:** testy Elm/E2E w `tasks.md` i `spec.md` (Requirement: Testy akceptacyjne); weryfikacja braku zapisów przy przełączaniu/placeholderze.

### Definition of done
- [x] Każde wymaganie ma scenariusz WHEN/THEN/AND (spełnione w `spec.md`).
- [x] Brak sprzeczności z istniejącymi specami; `apiary-views` (kolory akcji) i `ui-ux-apiary-list` (analiza stanu) są zgodne lub niesprzeczne.
- [x] Wszystkie pytania rozstrzygnięte lub oznaczone jako nieblokujące (brak blokujących).
- [x] Obszary checklisty pokryte z uzasadnieniem (powyżej).
- [x] `make test_openspec` w trybie strict przechodzi.
- [x] `#TO_REVIEW` zdjęty dopiero po powyższym.