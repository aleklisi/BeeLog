# Indeks speców serii UI/UX per widok

Niniejsza zmiana przygotowuje jedną specyfikację OpenSpec na każdy widok aplikacji BeeLog. Każdy spec zawiera analizę stanu obecnego widoku, możliwości poprawy UI/UX oraz wymagania ze scenariuszami (WHEN/THEN/AND) sprawdzalnymi dla telefonu (do ok. 639px) i laptopa/komputera (od 768px), zgodnie z `openspec/specs/ui-responsive-layout/spec.md`.

## Specy (jeden na widok)

| # | Widok | Spec | Status | Zakres UI/UX |
|---|---|---|---|---|
| 1 | Strona startowa / logowanie (publiczna, wylogowany) | `openspec/specs/ui-ux-landing-view/spec.md` | gotowy | Nagłówek, lista funkcji, CTA, ciemny motyw |
| 2 | Lista pasieczysk (panel: pasieki, trutowiska, pasieczyska towarowe) | `openspec/specs/ui-ux-apiary-list/spec.md` | gotowy | Karty pasieczysk, alerty uwagi, filtr, dodawanie, reorder |
| 3 | Ule w pasiece towarowej | `openspec/specs/ui-ux-commercial-hive-list/spec.md` | gotowy | Karty uli, reorder myszą/klawiatury, „Pokaż więcej” |
| 4 | Karta ula towarowego | `openspec/specs/ui-ux-hive-detail/spec.md` | do zaktualizowania | Edytor korpusów, notatki, dyktowanie, matka, NFC; nowe: zakładki, panele Varroa/ramka pracy/HiveNotes, ocena hodowlana |
| 5 | Lista ulików weselnych | `openspec/specs/ui-ux-mating-apiary-list/spec.md` | do zaktualizowania | Filtry, karty ulików, oś czasu, sekcja Zapotrzebowanie; nowe: zakładki Trutowiska / Zapotrzebowanie |
| 6 | Karta uлика weselnego | `openspec/specs/ui-ux-mating-hive-detail/spec.md` | gotowy | Oś czasu, stany przejść, ustawienia, historia |
| 7 | Hodowla matek (partie, kalendarz, analiza, komasowanie, Trello) | `openspec/specs/ui-ux-queen-rearing/spec.md` | do zaktualizowania | Gęste dane, formularze, wykresy, eksport; nowe: subwidoki BatchDetail/Calendar/Export/Resource/Trello |
| 8 | Zasoby hodowlane (matki, ramki hodowlane) | `openspec/specs/ui-ux-queen-rearing-resources/spec.md` | gotowy | Listy i formularze zasobów, szczegóły zasobu |
| 9 | Dzienne dostępności matek linii | `openspec/specs/ui-ux-queen-availability/spec.md` | gotowy | Tabela/karty dostępności, filtry dat i linii |
| 10 | Analiza wydajności | `openspec/specs/ui-ux-performance/spec.md` | gotowy | Filtry, metryki, eksport CSV |
| 11 | Widok zadań do zrobienia | `openspec/specs/ui-ux-todo-view/spec.md` | gotowy | Grupy nasilenia, karty zadań, pasek podsumowania |
| 12 | Ustawienia i konto | `openspec/specs/ui-ux-settings/spec.md` | do zaktualizowania | Sekcje zwijane, profil publiczny, Trello, ciemny motyw; nowe: zakładki pasiek i trutowisk |
| 13 | Publiczny katalog pasiek z mapą | `openspec/specs/ui-ux-public-directory/spec.md` | gotowy | Mapa Leaflet, lista profili, puste stany |
| 14 | Publiczny profil pszczelarza | `openspec/specs/ui-ux-public-profile/spec.md` | gotowy | Podgląd i edycja profilu, walidacja sluga, zdjęcie |

Nowe widoki i powierzchnie UI (specy do przygotowania):

| # | Widok / powierzchnia | Spec (do utworzenia) | Zakres UI/UX |
|---|---|---|---|
| 15 | Widoki dostępu (Brak dostępu, Błąd konfiguracji dostępu) | `openspec/specs/ui-ux-access/spec.md` | Ekrany allowlisty e-mail, komunikaty błędu konfiguracji |
| 16 | Strona 404 | `openspec/specs/ui-ux-not-found/spec.md` | Pusta strona nie znaleziono, powrót do katalogu |
| 17 | Powierzchnie wspólne wszystkich widoków | `openspec/specs/ui-ux-layout/spec.md` | Nagłówek Header, powiadomienia Notifications, modale Modals, baner zgody ConsentBanner, polityka prywatności PrivacyPolicy |

## Powiązania

- `openspec/specs/ui-responsive-layout/spec.md` — globalne zasady responsywności (telefon vs laptop), których wszystkie specy z tej serii używają i nie redefiniują.
- `openspec/changes/ui-ux-improvement-all-views/proposal.md` — decyzje programowe serii.
- `openspec/changes/ui-ux-improvement-all-views/design.md` — wspólne wytyczne projektowe.
- `openspec/changes/ui-ux-improvement-all-views/tasks.md` — lista zadań z kryteriami akceptacji.
- `openspec/changes/ui-ux-improvement-all-views/notes_and_questions.md` — wyniki review „Grill me”, otwarte pytania i ryzyka.
