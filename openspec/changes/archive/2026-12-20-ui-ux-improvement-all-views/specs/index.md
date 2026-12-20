# Indeks speców serii UI/UX per widok

Niniejsza zmiana przygotowuje jedną specyfikację OpenSpec na każdy widok aplikacji BeeLog. Każdy spec zawiera analizę stanu obecnego widoku, możliwości poprawy UI/UX oraz wymagania ze scenariuszami (WHEN/THEN/AND) sprawdzalnymi dla telefonu (do ok. 639px) i laptopa/komputera (od 768px), zgodnie z `openspec/specs/ui-responsive-layout/spec.md`.

## Specy (jeden na widok)

| # | Widok | Spec | Status | Zakres UI/UX |
|---|---|---|---|---|
| 1 | Strona startowa / logowanie (publiczna, wylogowany) | `openspec/specs/ui-ux-landing-view/spec.md` | gotowy | Nagłówek, lista funkcji, CTA, ciemny motyw |
| 2 | Lista pasieczysk (panel: pasieki, trutowiska, pasieczyska towarowe) | `openspec/specs/ui-ux-apiary-list/spec.md` | gotowy | Karty pasieczysk, alerty uwagi, filtr, dodawanie, reorder |
| 3 | Ule w pasiece towarowej | `openspec/specs/ui-ux-commercial-hive-list/spec.md` | zaktualizowany 2026-12-20 | Reorder przez przeciąganie całej karty (bez uchwytu), strzałki klawiatury, „Pokaż więcej” |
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

## Audyt widoków — uzupełnienia 2026-12-20

Audyt porównuje istniejące specy z modułami `frontend/src/Views/` i funkcjami udokumentowanymi w `README.md`. Poniższe punkty są kandydatami na wymagania przy kolejnych aktualizacjach speców; nie zakładają zmiany zachowania biznesowego.

| Obszar | Co już działa / luka w opisie | Warto doprecyzować w specu per widok |
|---|---|---|
| Lista pasieczysk (`ApiaryList`) | Sortowanie kart przez przeciąganie, filtrowanie typów i sekcja zapotrzebowania; dotychczasowe kryteria siatki desktopowej nie uwzględniają reorderu | Uchwyt/alternatywa klawiaturowa i dotykowa, stan filtra przy powrocie, pusty wynik filtra oraz komunikat błędu/ładowania |
| Lista uli (`PasieczyskoTowarowe`) | Podwidoki Ule, Monitorowanie warrozy, Poławianie pyłku, Ustawienia i Zbiór; część specu skupia się wyłącznie na Varroa | Widoczność warunkowych zakładek, zawijanie/przewijanie paska, zachowanie aktywnej zakładki, stany puste/ładowania wykresów oraz dostępność nieaktywnych uli |
| Karta ula (`HiveDetail`, `HiveNotes`, panele) | Zakładki i panele są rozbudowane; wymagań dla tagów jest dużo, ale niewiele kryteriów pokrywa główne przełączanie paneli | Warunkowe zakładki, zachowanie szkicu i aktywnej zakładki, walidacja/błąd zapisu, cofnięcie usunięcia oraz zachowanie fokusów po zmianie zakładki |
| Trutowisko (`Trutowisko`) | Zakładki Ule/Ustawienia, zapotrzebowanie w osobnym widoku oraz grupowanie ulików według komór (A–D) | Stan pusty osobno dla listy i komory, czytelne nagłówki komór, filtrowanie/sortowanie oraz komunikaty o brakujących danych |
| Karta ulika (`UlikDetail`) | Zakładki Widok główny/Ustawienia, do czterech komór z osobnym stanem i historią; stary opis nie uwzględnia komór | Czytelne oznaczenie aktywnej komory, dostępność klawiaturą, daty i oś czasu przy wąskim ekranie, ochrona przed utratą niezapisanych zmian |
| Hodowla matek (`QueenRearing/*`) | Lista, szczegóły, oś czasu, kalendarz, analiza, zasoby, eksport, przypisania i Trello | Dla każdego podwidoku osobne kryteria pustego/błędu/ładowania, kalendarz małego ekranu, potwierdzenie działań masowych i długie nazwy zasobów |
| Zasoby i dostępność matek | Widoki tabelaryczne/daty są gęste; obecne specy obejmują głównie responsywność i filtry | Przewijanie lokalne z widocznym kontekstem, zakres/zmiana miesiąca, brak wyników oraz błędy walidacji formularzy |
| Wydajność | Filtry i eksport CSV; brakuje kryteriów dla częściowych/brakujących metryk | Rozróżnienie „brak danych” od zera, stan ładowania, opis jednostek i zakresu dat oraz informacja o błędzie eksportu |
| Ustawienia | Sześć zakładek, szkice ustawień pasiek/trutowisk i obszary potencjalnie destrukcyjne | Oznaczenie niezapisanych zmian przy przełączeniu/wyjściu, stan błędu zapisu, długie etykiety EN i kolejność fokusu w zakładkach |
| To-Do | Kategorie czasowe i nawigacja; spec nie obejmuje pełnego przypadku braku zadań i równoległych źródeł | Pusty stan, grupy bez wyników, typ/źródło zadania i powrót do właściwej komory/obiektu |
| Publiczny katalog/profil | Mapa, profile i edycja; trzeba objąć stan mapy i odmowę geolokalizacji | Brak wyników, błąd/uszkodzone współrzędne, lista dostępna bez mapy, linki kontaktowe oraz podgląd profilu przy braku pól opcjonalnych |
| Dostęp/404/layout (nowe) | Widoki `Access`, `NotFound` i komponenty wspólne nadal nie mają speców | Mobile/dark mode, semantyczne komunikaty błędów, nawigacja bez pętli, modal z klawiaturą/scroll-lock, powiadomienia i baner zgody bez zasłaniania treści |

### Zakres audytu i źródła

- Sprawdzono 37 plików w `frontend/src/Views/`, listę funkcji w `README.md`, aktualne 14 speców `openspec/specs/ui-ux-*/spec.md` oraz powiązane zakładki i przepływy w kodzie.
- Nie zmieniano modelu danych, uprawnień, reguł Firestore ani zachowania aplikacji. Propozycje kosztowo wrażliwe (np. nowe odczyty/automatyczne odświeżanie) wymagają osobnej decyzji i nie są rekomendowane przez ten audyt.
- Audyt nie oznacza, że wszystkie wymienione problemy są potwierdzonymi defektami; to luki pokrycia wymagań i punkty do sprawdzenia podczas implementacji.

## Powiązania

- `openspec/specs/ui-responsive-layout/spec.md` — globalne zasady responsywności (telefon vs laptop), których wszystkie specy z tej serii używają i nie redefiniują.
- `openspec/changes/ui-ux-improvement-all-views/proposal.md` — decyzje programowe serii.
- `openspec/changes/ui-ux-improvement-all-views/design.md` — wspólne wytyczne projektowe.
- `openspec/changes/ui-ux-improvement-all-views/tasks.md` — lista zadań z kryteriami akceptacji.
- `openspec/changes/ui-ux-improvement-all-views/notes_and_questions.md` — wyniki review „Grill me”, otwarte pytania i ryzyka.
