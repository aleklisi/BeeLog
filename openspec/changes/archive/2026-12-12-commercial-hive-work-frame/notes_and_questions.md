# Otwarte pytania i decyzje (ramka pracy w uliach towarowych) — Grill me

Data review: 2026-12-10. Review wykonany wg `openspec/templates/grill-me.md` na kodzie, specyfikacjach (`hives`, `todo-view-issues-navigation`, `collapsible-hive-settings`), `README.md` i `AGENTS.md`. Decyzje produktowe oznaczone jako wymagające potwierdzenia użytkownika przed implementacją; przyjęto warianty rekomendowane, odwracalne na etapie szkicu.

## Niejednoznaczności, założenia i ryzyka (przed pytaniami)
- „W ustawieniach ula” może znaczyć ustawienia globalne użytkownika albo ustawienia konkretnego ula — przyjęto per ul (pkt 1 decyzji w proposal), bo cykl sekcji jest stanem pojedynczego ula.
- „Alert z akcją todo z czerwonym wykrzyknikiem” nie rozstrzyga, czy chodzi o pozycję To-Do o wadze krytyczny, czy o czerwone „!” na karcie pasieczyska znane z ulików weselnych — patrz Q3.
- „Od ponad tygodnia” nie określa daty odniesienia, gdy nigdy nic nie wycięto (ul nie ma pola daty utworzenia) — patrz Q1.
- Typ `Note` nie ma dziś pola tagów; równoległa zmiana `commercial-hive-note-tagging` definiuje już ogólny model tagów (`tags`, limit 5, tagi własne, filtr), ale nie listy standardowej z „Ramka pracy” ani tagowania automatycznego — patrz Q4.
- Źródło prawdy dla cyklu (notatki vs pola ula) wpływa na zachowanie przy usuwaniu notatek i stronicowaniu — patrz Q5.
- Ryzyko: podwójny zapis (notatka + pola ula) bez transakcji — złagodzono kolejnością zapisów (design.md).

## Decyzje (potwierdzone przez zleceniodawcę w treści zadania)
1.Wsparcie wyłącznie dla uli towarowych; w ustawieniach ula pojawia się „używa ramki pracy”.
2. Alert, gdy sekcji nie wycinano ponad tydzień, jako alert z akcją To-Do (czerwony wykrzyknik).
3. Start od sekcji 1; po każdym wycięciu kolejna sekcja wg cyklu 1, 2, 3, 1, 2, 3…
4. Wycięcie dodaje do historii notatkę z numerem sekcji, datą wycięcia i tagiem „Ramka pracy”.

## Decyzje przyjęte jako rekomendowane założenia (do potwierdzenia, nieblokujące szkicu)
5. Flaga per ul `usesWorkFrame` + pola stanu na ulu; brak globalnego przełącznika (proposal: Decisions 1–2).
6. Data odniesienia pierwszego alertu = data włączenia ramki (`workFrameEnabledAt`); po wycięciu = data ostatniego wycięcia (Q1).
7. Panel podpowiada sekcję, ale pozwala wybrać ręcznie 1–3 (Q2).
8. Alert wyłącznie jako pozycja To-Do `Critical`; bez czerwonego „!” na karcie pasieczyska (Q3).
9. Minimalne pole `tags` w `Note` z chipami współdzielone ze zmianą `commercial-hive-note-tagging`; tag „Ramka pracy” nadawany automatycznie jako tag własny (Q4).
10. Stan operacyjny na ulu, notatka = historia; usunięcie notatki nie cofa cyklu (Q5).

## Pytania decyzyjne (Grill me)
### Q1 — Od kiedy liczyć „ponad tydzień”, gdy nigdy nic nie wycięto? (Właściciel: użytkownik; wpływ: pierwsze wystąpienie alertu; status: nieblokujące szkicu, potwierdzić przed implementacją)
- A. Od włączenia flagi (data zapisywana przy pierwszym włączeniu). **Rekomendacja** — brak natychmiastowego alertu po włączeniu; wymaga jednego pola daty.
- B. Natychmiast po włączeniu (brak wycięć = zaległość). Prostiej, ale zaskakuje alertem przy konfiguracji funkcji.
- C. Od utworzenia ula / ostatniej inspekcji. Ul nie ma daty utworzenia; ostatnia notatka nie musi mieć związku z ramką — mylące.

### Q2 — Czy wolno wyciąć sekcję inną niż podpowiadana? (Właściciel: użytkownik; wpływ: formularz i cykl; status: nieblokujące)
- A. Tak, wybór 1–3, cykl od faktycznie wyciętej. **Rekomendacja** — pszczelarz może realnie wyciąć inną sekcję; zapis odzwierciedla fakty.
- B. Nie, tylko podpowiadana. Mniej pomyłek, ale brak odwzorowania rzeczywistości i obejść przy błędzie.

### Q3 — Który alert: To-Do `Critical`, ostrzeżenie, czy czerwone „!” na karcie pasieczyska? (Właściciel: użytkownik; wpływ: widoczność i zakres; status: nieblokujące)
- A. Pozycja To-Do `Critical` z akcją do karty ula. **Rekomendacja** — spełnia „czerwony” alert z akcją, reuse istniejącego mechanizmu i badge'a menu.
- B. Pozycja To-Do `Warning`. Żółty badge, słabszy sygnał niż prosił zleceniodawca.
- C. Dodatkowo czerwone „!” na liście pasieczysk (jak uliki weselne). Większy zakres: konieczne powiązanie listy uli z wyliczanymi alertami; odłożone poza tę zmianę.

### Q4 — Jak zapisać tag „Ramka pracy”, skoro `Note` nie ma tagów? (Właściciel: użytkownik/implementacja; wpływ: model danych i współpraca ze zmianą `commercial-hive-note-tagging`; status: nieblokujące)
- A. Współużytkować pole `tags` ze zmianą tagowania i nadać „Ramka pracy” automatycznie jako tag własny. **Rekomendacja** — prawdziwy tag, zgodny z nowym modelem (limit 5, ≤ 24 znaków); automatyczne nadanie dotyczy tylko notatek wycięć.
- B. Dodać „Ramka pracy” do listy standardowej zmiany tagowania (preferowane). Wymaga zmiany tamtej specyfikacji (nowy klucz i etykieta EN); rozważenia przy wdrażaniu obu zmian.
- C. Tylko prefiks w tekście notatki, np. `[Ramka pracy]`. Zero zmian modelu, ale nie jest to tag i utrudnia przyszłe filtrowanie po tagach.

### Q5 — Skąd wynikać ma kolejna sekcja i data ostatniego wycięcia? (Właściciel: implementacja; wpływ: niezawodność; status: nieblokujące)
- A. Pola stanu na ulu aktualizowane przy wycięciu. **Rekomendacja** — działa bez wczytanych notatek, odporne na edycję/usunięcie notatki.
- B. Wyliczanie z notatek oznaczonych tagiem. Jedno źródło, ale parsowanie tekstu i stronicowanie notatek osłabiają regułę To-Do.

### Q6 — Czy datę wycięcia można wprowadzić wstecz? (Właściciel: użytkownik; wpływ: formularz i alert; status: nieblokujące)
- A. Tak: domyślnie dzisiaj, wolno przeszłość, nie wolno przyszłości. **Rekomendacja** — pozwala zapisać wycięcie po fakcie.
- B. Nie: zawsze data zapisu. Prościej, ale zgubione wycięcie sprzed kilku dni zakłamuje liczenie tygodnia.

## Ocena obszarów Grill me
- **Zachowanie produktu / UX:** checkbox w istniejących Ustawieniach, panel operacyjny poza nimi (zgodnie z `collapsible-hive-settings`), cykl i alert z To-Do; Q2/Q3/Q6 otwarte powyżej.
- **Model danych / Firestore:** 4 pola na dokumencie ula + `tags` na notatce; brak nowej kolekcji i migracji; ryzyko podwójnego zapisu opisane w design.md.
- **Uprawnienia i bezpieczeństwo:** bez zmian reguł; pola w dokumentach właściciela; brak danych publicznych. Weryfikacja: `make rules_test`.
- **Przypadki brzegowe / błędy:** brak dat odniesienia ⇒ brak alertu; dokładnie 7 dni ⇒ brak alertu; uszkodzona data ⇒ brak alertu; błąd zapisu ⇒ zachowany szkic; usunięcie notatki nie cofa cyklu.
- **Offline, PWA, mobile, dark:** istniejące porty Firestore i wzorce zapisu pól/notatek; panel i checkbox wg standardów UI (44 px, kontrast), testy w obu motywach w tasks 3.3.
- **Wydajność i koszt:** reguła To-Do czyta pola ula (bez pobierania notatek); wycięcie = 1 zapis notatki + 1 aktualizacja ula; brak zapytań kolekcji.
- **Testy i akceptacja:** unit testy cyklu, reguły i walidacji; E2E wycięcia i tagu; `make test_openspec` strict; kryteria w scenariuszach spec.md.

## Fakty AI-resolvable
- Model ula i brak pól ramki pracy/tagów: `frontend/src/Types/Core.elm` (`Hive` linie 82–101, `Note` linie 153–161).
- Jedyna zwijana sekcja „Ustawienia” i wzorzec checkboxa `hasSuper`: `frontend/src/Views/HiveDetail.elm` linie 41, 66–69.
- Generyczna aktualizacja pól ula i parsowanie bool/int: `frontend/src/index.js` (port `jsUpdateHive`, ok. linii 3103) oraz `UpdateHiveField` w `Main.elm` (linia 3442).
- Port zapisu notatki bez tagów: `jsSaveNote` w `Main.elm` (linia 616) i `index.js` (linia 3292).
- Alerty To-Do: `frontend/src/Todo/Rules.elm` (`hiveRules`, reguła inspekcji linie 302–350), wagi/kolory w `frontend/src/Types/Todo.elm` (`Critical` = `#e74c3c`), czerwony badge w `frontend/src/Views/Todo.elm` (linie 298–308).
- Czerwone „!” dotyczy dziś wyłącznie ulików weselnych: `frontend/src/Views/ApiaryList.elm` linie 161–185 (`attentionNames`), źródło `ulikAttentionReasons` w `Views/Trutowisko.elm`.
- Zmiana `commercial-hive-note-tagging` (proposal + specy `hive-note-tagging`): model `tags: List String`, limit 5 tagów, tagi własne ≤ 24 znaków, lista standardowa bez „Ramka pracy”, „tagowanie automatyczne” poza zakresem — ramka pracy współużytkuje pole i automatycznie nadaje jeden tag własny przy wycięciu.
- Stronicowanie notatek ula: `notesHasMore` / „Pokaż więcej” w `HiveDetail.elm` (linie 235–252).

## Status `#TO_REVIEW`
Nie dodano znacznika `#TO_REVIEW`: pytania Q1–Q6 mają rekomendowane, jawne założenia i są oznaczone jako nieblokujące szkicu specyfikacji; wymagają potwierdzenia użytkownika przed fazą apply. Pozytywna odpowiedź na którekolwiek pytanie zmienia odpowiednie wymaganie w `spec.md` przed implementacją.
