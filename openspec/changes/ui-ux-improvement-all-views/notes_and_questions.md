# Grill me — notatki i pytania (serie UI/UX per widok)

## Decyzje (potwierdzone)

1. **Jeden widok, nie dwie wersje.** Każdy widok jest jedną implementacją Elm; telefon i laptop obsługiwane przez Tailwind (modyfikatory `sm:`/`md:`/`lg:`) oraz istniejące media queries w `styles.css`. Nie tworzymy osobnych widoków ani osobnych arkuszy CSS per urządzenie — zgodnie z `openspec/specs/ui-responsive-layout/spec.md` („bez utrzymywania osobnych wersji widoków”).
2. **Specy to wymagania, nie kod.** Niniejsza zmiana przygotowuje tylko specy OpenSpec per widok; implementacja poprawek UI nastąpi w osobnych zadaniach (apply/archive kolejnych zmian).
3. **Język speców:** polski (język projektu i użytkownika; zgodny z `openspec/specs/ui-responsive-layout/spec.md`).
4. **Konteksty urządzeń w każdym specie:** wymagania i scenariusze muszą obejmować telefon (do ok. 639px) oraz laptop/desktop (od 768px).
5. **Ciemny motyw:** wszystkie poprawki UI muszą być czytelne w obu motywach z zachowaniem istniejących ról kolorystycznych z `styles.css`.
6. **Stan po proposali (2026-12-10):** 14 speców per widok już istnieje w `openspec/specs/ui-ux-/`. Po proposali przybyły nowe widoki i powierzchnie UI: ekrany dostępu (`AccessDenied`, `AccessConfigError` z allowlisty e-mail), strona 404 (`NotFound`) oraz powierzchnie wspólne (nagłówek `Header`, powiadomienia `Notifications`, modale `Modals`, baner zgody `ConsentBanner`, polityka prywatności `PrivacyPolicy`). Zaktualizowane widoki: `ui-ux-hive-detail` (zakładki, panele Varroa/ramka pracy/HiveNotes, ocena hodowlana), `ui-ux-settings` (zakładki sekcji pasiek i trutowisk), `ui-ux-queen-rearing` (subwidoki partii), `ui-ux-mating-apiary-list` (zakładki Trutowiska / Zapotrzebowanie). Te specy wymagają zaktualizowania, a nowe widoki — własnych speców.

## Otwarte pytania (nieblokujące, właściciel: zespół / kolejne apply)

1. **Czy per-widokowe poprawki Tailwind trafią do `styles.css` (media queries), czy do klas Tailwind w Elm?** — Wpływ na implementację: klasy w Elm są spójne z resztą kodu; `styles.css` nadaje się dla globalnych reguł. Zalecane: klasy Tailwind w Elm, ewentualnie nowe reguły w `styles.css` tylko tam, gdzie inline `style` zastępuje klasę. Nie blokuje speców.
2. **Czy dodać testy E2E Playwright dla układu na telefonie (viewport 375x812) i laptopie (1280x800) per widok?** — Zalecane tak (odniesienie w `ui-responsive-layout` Req. 7); decyzja przy implementacji. Nie blokuje speców.
3. **Czy pokryć specami też widoki modalne / potwierdzenia (usunięcie konta, edycja uła, ułika) osobno?** — Uwzględnione w ramach specu widoku, w którym modal się pojawia, oraz w `ui-ux-layout` dla wspólnych modali. Nie blokuje.
4. **Czy powierzchnie wspólne (`ui-ux-layout`) traktować jako osobny spec, czy dodać do każdego specu per widok?** — Zalecane: osobny spec `ui-ux-layout` + odniesienie w każdym specu per widok. Nie blokuje.

## Ryzyka

- Duża liczba gęstych danych na małych ekranach (koszty partii hodowlanych, harmonogram w Settings, tabele Performance) — wymaga układów kartowych/lokalnego przewijania per widok, nie globalnego rozwiązania.
- Inline `style` w widokach Elm utrudnia nadpisywanie przez Tailwind; przy implementacji może być konieczna zamiana na klasy.
- Wiele subwidoków w `QueenRearing` i zakładek w `Settings`/`HiveDetail` — każda zakładka/subwidok to osobna powierzchnia UI do przeanalizowania per spec.

## Obszary z checklisty Grill me — ustalenie zakresu

- Zachowanie produktu i przepływ użytkownika: omówione (każdy spec per widok).
- Model danych / Firestore: nie zmieniane (specy tylko UI/UX) — nie dotyczy.
- Uprawnienia i bezpieczeństwo: nie zmieniane — nie dotyczy (ekrany dostępu są tylko komunikaty UI, allowlista w osobnej zmianie).
- Przypadki brzegowe i stany błędów: puste stany, błędy walidacji, ładowanie, strona 404 w każdym specu.
- Offline / PWA / urządzenia mobilne / tryb ciemny: urządzenia mobilne i tryb ciemny w każdym specu; PWA nie dotyczy.
- Wydajność i koszt Firestore: nie zmieniane — nie dotyczy.
- Testy i kryteria akceptacji: scenariusze WHEN/THEN/AND w każdym specu.

## Definition of Done dla serii

- 17 speców per widok/powierzchnię w `openspec/specs/ui-ux-*/` (14 istnieje, 3 nowe: `access`, `not-found`, `layout`).
- 4 specy zaktualizowane (`hive-detail`, `mating-apiary-list`, `queen-rearing`, `settings`) z nowymi zakładkami/panelami/subwidokami.
- Każde wymaganie ma scenariusz z WHEN/THEN/AND.
- `make test_openspec` przechodzi w trybie strict.
- Brak otwartych pytań blokujących.
