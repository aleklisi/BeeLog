# Grill me — notatki i pytania (serie UI/UX per widok)

## Decyzje (potwierdzone)

1. **Jeden widok, nie dwie wersje.** Każdy widok jest jedną implementacją Elm; telefon i laptop obsługiwane przez Tailwind (modyfikatory `sm:`/`md:`/`lg:`) oraz istniejące media queries w `styles.css`. Nie tworzymy osobnych widoków ani osobnych arkuszy CSS per urządzenie — zgodnie z `openspec/specs/ui-responsive-layout/spec.md` („bez utrzymywania osobnych wersji widoków”).
2. **Specy to wymagania, nie kod.** Niniejsza zmiana przygotowuje tylko specy OpenSpec per widok; implementacja poprawek UI nastąpi w osobnych zadaniach (apply/archive kolejnych zmian).
3. **Język speców:** polski (język projektu i użytkownika; zgodny z `openspec/specs/ui-responsive-layout/spec.md`).
4. **Konteksty urządzeń w każdym specie:** wymagania i scenariusze muszą obejmować telefon (do ok. 639px) oraz laptop/desktop (od 768px).
5. **Ciemny motyw:** wszystkie poprawki UI muszą być czytelne w obu motywach z zachowaniem istniejących ról kolorystycznych z `styles.css`.

## Otwarte pytania (nieblokujące, właściciel: zespół / kolejne apply)

1. **Czy per-widokowe poprawki Tailwind trafią do `styles.css` (media queries), czy do klas Tailwind w Elm?** — Wpływ na implementację: klasy w Elm są spójne z resztą kodu; `styles.css` nadaje się dla globalnych reguł. Zalecane: klasy Tailwind w Elm, ewentualnie nowe reguły w `styles.css` tylko tam, gdzie inline `style` zastępuje klasę. Nie blokuje speców.
2. **Czy dodać testy E2E Playwright dla układu na telefonie (viewport 375x812) i laptopie (1280x800) per widok?** — Zalecane tak (odniesienie w `ui-responsive-layout` Req. 7); decyzja przy implementacji. Nie blokuje speców.
3. **Czy pokryć specami też widoki modalne / potwierdzenia (usunięcie konta, edycja uła, ułika) osobno?** — Uwzględnione w ramach specu widoku, w którym modal się pojawia. Nie blokuje.

## Ryzyka

- Duża liczba gęstych danych na małych ekranach (koszty partii hodowlanych, harmonogram w Settings, tabele Performance) — wymaga układów kartowych/lokalnego przewijania per widok, nie globalnego rozwiązania.
- Inline `style` w widokach Elm utrudnia nadpisywanie przez Tailwind; przy implementacji może być konieczna zamiana na klasy.

## Obszary z checklisty Grill me — ustalenie zakresu

- Zachowanie produktu i przepływ użytkownika: omówione (każdy spec per widok).
- Model danych / Firestore: nie zmieniane (specy tylko UI/UX) — nie dotyczy.
- Uprawnienia i bezpieczeństwo: nie zmieniane — nie dotyczy.
- Przypadki brzegowe i stany błędów: puste stany, błędy walidacji, ładowanie w każdym specie.
- Offline / PWA / urządzenia mobilne / tryb ciemny: urządzenia mobilne i tryb ciemny w każdym specie; PWA nie dotyczy.
- Wydajność i koszt Firestore: nie zmieniane — nie dotyczy.
- Testy i kryteria akceptacji: scenariusze WHEN/THEN/AND w każdym specie.

## Definition of Done dla serii

- 14 speców per widok w `openspec/specs/ui-ux-*/`.
- Każde wymaganie ma scenariusz z WHEN/THEN/AND.
- `make test_openspec` przechodzi w trybie strict.
- Brak otwartych pytań blokujących.
