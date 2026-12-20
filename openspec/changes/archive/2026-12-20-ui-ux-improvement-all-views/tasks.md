# Zadania: seria speców UI/UX per widok

Każde zadanie = jeden spec OpenSpec w `openspec/specs/ui-ux-<widok>/spec.md` z analizą stanu obecnego, możliwościami poprawy UI/UX (telefon vs laptop) i wymaganiami ze scenariuszami. Uzupełnienia z audytu 2026-12-20 są w `specs/index.md`; przy kolejnym substantive update należy przenieść odpowiednie punkty do wymagań właściwego specu.

Specy già istniejące (utworzone 2026-12-10):

- [x] 1.1 `ui-ux-landing-view` — strona startowa / logowanie: nagłówek, lista funkcji, CTA, ciemny motyw
- [x] 1.2 `ui-ux-apiary-list` — lista pasieczysk: karty, alerty uwagi, filtr, dodawanie, reorder
- [x] 1.3 `ui-ux-commercial-hive-list` — ule w pasiece towarowej: karty uli, reorder, „Pokaż więcej”
- [x] 1.4 `ui-ux-hive-detail` — karta ula towarowego: edytor korpusów, notatki, dyktowanie, matka, NFC **[do zaktualizowania: zakładki, panele Varroa/ramka pracy/HiveNotes, ocena hodowlana]**
- [x] 1.5 `ui-ux-mating-apiary-list` — lista ulików weselnych: filtry, karty, oś czasu, Zapotrzebowanie **[do zaktualizowania: zakładki Trutowiska / Zapotrzebowanie]**
- [x] 1.6 `ui-ux-mating-hive-detail` — karta uлика weselnego: oś czasu, stany przejść, historia
- [x] 1.7 `ui-ux-queen-rearing` — hodowla matek: partie, kalendarz, analiza, komasowanie, Trello **[do zaktualizowania: subwidoki BatchDetail/Calendar/Export/Resource/Trello]**
- [x] 1.8 `ui-ux-queen-rearing-resources` — zasoby hodowlane: matki i ramki hodowlane, szczegóły zasobu
- [x] 1.9 `ui-ux-queen-availability` — dzienna dostępność matek linii: filtry, widok dostępności
- [x] 1.10 `ui-ux-performance` — analiza wydajności: filtry, metryki, eksport CSV
- [x] 1.11 `ui-ux-todo-view` — widok zadań: grupy nasilenia, karty, pasek podsumowania
- [x] 1.12 `ui-ux-settings` — ustawienia i konto: sekcje zwijane, profil publiczny, Trello, ciemny motyw **[do zaktualizowania: zakładki pasiek i trutowisk]**
- [x] 1.13 `ui-ux-public-directory` — publiczny katalog pasiek z mapą: mapa, lista profili
- [x] 1.14 `ui-ux-public-profile` — publiczny profil pszczelarza: podgląd i edycja profilu

Nowe widoki i powierzchnie UI (specy do przygotowania):

- [ ] 1.15 `ui-ux-access` — widoki dostępu: ekrany „Brak dostępu” i „Błąd konfiguracji dostępu” (allowlista e-mail)
- [ ] 1.16 `ui-ux-not-found` — strona 404: komunikat, powrót do katalogu pasiek
- [ ] 1.17 `ui-ux-layout` — powierzchnie wspólne: nagłówek Header, powiadomienia Notifications, modale Modals, baner zgody ConsentBanner, polityka prywatności PrivacyPolicy

Audyt 2026-12-20: przejrzano 14 istniejących speców i 37 modułów widoków. Wskazano braki pokrycia (stany błędów/pustych danych, zakładki/podwidoki, klawiatura, długie treści i przypadki brzegowe). Zaktualizowano zakres serii; nie oznacza to jeszcze synchronizacji wymagań do każdego z 14 głównych speców.

Kryteria akceptacji każdego zadania: spec przechodzi `openspec validate --all --strict`, zawiera scenariusze dla telefonu i laptopa, odnosi się do `openspec/specs/ui-responsive-layout/spec.md`. Zadania 1.4, 1.5, 1.7, 1.12 uwzględniają nowe zakładki, panele i subwidoki.
