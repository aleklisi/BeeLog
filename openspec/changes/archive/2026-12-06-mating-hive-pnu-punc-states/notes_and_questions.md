# Notatki i pytania — stany PNU/PUNC ulików weselnych

## Grill me — zakres

Zmiana dotyczy zachowania produktu (maszyna stanów), modelu danych (nowe wartości `state`) i zakresu funkcji, więc podlega obowiązkowemu przeglądowi „Grill me”. Nie jest to zmiana redakcyjna.

## Fakty AI-resolvable (ze źródłami)

- Obecne stany: `PustyUlik (P)`, `Bezmatek (B)`, `ZMatecznikiem (M)`, `MatkaWygryziona (N)`, `MatkaCzerwi (UNC)` — `frontend/src/Types/Core.elm:87`.
- Konwersje string/label/decoder: `frontend/src/Types/Helpers.elm:13-52`; fallback nieznanych wartości na `Bezmatek` — `Helpers.elm:52`.
- Ręczne przyciski przejść: `frontend/src/Views/UlikDetail.elm:237-270`.
- Alerty uwagi (stringi `z_matecznikiem`, `matka_wygryziona`): `frontend/src/Views/Trutowisko.elm:16-77`.
- Handler `TransitionUlikState` i zapis historii/Firestore: `frontend/src/Main.elm:3334-3403`; `isReset` dla `Bezmatek`/`PustyUlik` — `Main.elm:3352`.
- `model.currentDate` ustawiane przez `CurrentDateReceived`: `frontend/src/Main.elm:2755`.
- Kolory stanów: `frontend/src/Views/UlikDetail.elm:14-30`.
- Wymaganie `ui-theme-colors` enumeruje B/M/N/UNC: `openspec/specs/ui-theme-colors/spec.md:31-42`.
- CSV `Performance.elm` ma kolumny `B / M / N / UNC / P`: `frontend/src/Performance.elm:327-329`.

## Potwierdzone decyzje

1. Wejście w `(PNU)`/`(PUNC)` jest automatyczne i sterowane datą (`currentDate` + oczekiwane terminy).
2. Dotychczasowe ręczne przejścia pozostają obok nowych.
3. `(PNU)` po terminie unasiennienia samoczynnie wchodzi w `(PUNC)` (jak `(N)`).
4. Alert uwagi: `(PNU)` jak `(N)`, `(PUNC)` jak `(UNC)` — założenie spójności, do potwierdzenia przy implementacji (nieblokujące).
5. CSV w `Performance.elm` rozszerzony o `PNU`/`PUNC` — **BREAKING**, kolumny dopisane na końcu.

## Pytania rozstrzygnięte

- Jak ulik wchodzi w nowe stany? → Automatycznie po dacie (decyzja 1).
- Czy istniejące ręczne przejścia zostają? → Tak, obok nowych (decyzja 2).
- Czy `(PNU)` samoczynnie przechodzi w `(PUNC)`? → Tak (decyzja 3).

## Otwarte pytania

- (Nieblokujące) Czy alerty uwagi mają traktować `(PNU)`/`(PUNC)` zgodnie z założeniem z decyzji 4? Właściciel: użytkownik. Wpływ: zachowanie filtrów „wymagające akcji”. Nie blokuje zdjęcia `#TO_REVIEW`.
- (Nieblokujące) Czy rozszerzenie CSV jest akceptowalne jako BREAKING, czy kolumny mają być ukryte do czasu zgody konsumentów? Właściciel: użytkownik. Wpływ: format eksportu. Nie blokuje.

## Ocena obszarów checklisty

- Zachowanie produktu i przepływ użytkownika — objęte decyzjami 1-3 i scenariuszami `mating-apiaries`.
- Model danych i Firestore — nowe wartości `state`; bez migracji; forward-only.
- Uprawnienia i bezpieczeństwo — bez zmian (brak nowych zasobów/akcji wrażliwych).
- Przypadki brzegowe i stany błędów — scenariusze „termin nieosiągnięty” oraz łańcuch `M→PNU→PUNC`.
- Offline/PWA/mobile/`dark:` — nowe kolory z kontrastem w obu motywach; brak nowych zależności sieciowych poza istniejącym zapisem.
- Wydajność i koszt — przebieg oceny dat po wczytaniu i zmianie `currentDate`; zapis tylko przy faktycznej zmianie stanu.
- Testy i kryteria akceptacji — zadania 1.2, 2.2, 3.2, 4.1, 5.1, 5.2 w `tasks.md`.

## Definition of done

- Każde wymaganie ma co najmniej jeden scenariusz `#### Scenario:` z WHEN/THEN — spełnione.
- Brak sprzeczności z istniejącymi specyfikacjami; `ui-theme-colors` zaktualizowane.
- Brak otwartych pytań blokujących.
- `make test_openspec` — do uruchomienia w ramach walidacji poniżej.