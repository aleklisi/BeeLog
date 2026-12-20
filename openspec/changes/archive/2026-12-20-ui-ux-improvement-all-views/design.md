# Design: UI i UX wszystkich widoków — decyzje projektu

## Cel dokumentu

Zbiera decyzje projektowe wspólne dla całej serii speców UI/UX per widok, tak aby każdy spec per widok mógł się do nich odwoływać zamiast powtarzać ustalenia. Nie zastępuje `openspec/specs/ui-responsive-layout/spec.md` — uzupełnia je o wytyczne specyficzne dla serii.

## Podejście responsywne: telefon i laptop w jednym widoku

Style nie są rozbijane na dwie osobne wersje widoków ani dwa osobne arkusze CSS. Każdy widok jest jedną implementacją Elm, która dostosowuje się do urządzenia za pomocą Tailwind CSS:

| Kontekst | Zakres | Układ | Interakcja |
|---|---|---|---|
| Telefon | do ok. 639px (`sm:`) | Jednokolumnowy; pola na pełną szerokość; nagłówek z zawijaniem akcji; karty zamiast szerokich tabel | Dotyk, cele ≥ 44px, odstępy między elementami |
| Laptop / desktop | od 768px (`md:`/`lg:`) | Wielokolumnowe siatki i tabele; formularze z ograniczoną szerokością czytania; nagłówek z akcjami obok tytułu | Mysz, klawiatura (strzałki, drag-and-drop), hover |

Realizacja: klasy Tailwind z modyfikatorami (`sm:`, `md:`, `lg:`) oraz istniejące media queries w `frontend/src/styles.css` (`@media (max-width: 640px)`, `@media (min-width: 768px)`). Ciemny motyw (`.dark`) działa identycznie w obu kontekstach.

## Wytyczne wspólne dla wszystkich widoków

1. **Brak poziomego przepełnienia** — każdy widok mieści się w viewportcie od 360px szerokości (telefon) zgodnie z `ui-responsive-layout`.
2. **Cele dotykowe** — każdy interaktywny element ma min. wysokość 44px i wyraźne odstępy od sąsiadów na telefonie.
3. **Formularze** — na telefonie pola układają się jedno pod drugim na pełnej szerokości; na laptopie powiązane pola mogą być obok siebie (grid `auto-fit`), ale z ograniczonym marginesem czytania.
4. **Nagłówki widoków** — tytuł plus akcje; na telefonie przyciski układają się pod tytułem lub zawijają do następnego wiersza bez nakładania się etykiet.
5. **Długie teksty** (nazwy pasiek, uli, adresy, e-maile) — zawijanie (`overflow-wrap: anywhere`) lub kontrolowane skracanie, bez rozpychania układu.
6. **Tabele i harmonogramy** — na telefonie jako karty pionowe lub w lokalnie przewijanym kontenerze; nawigacja i główne akcje zostają widoczne.
7. **Modale i menu** — mieszczą się w szerokości i wysokości ekranu telefonu, przewijają się wewnętrznie, przyciski zamknięcia i głównej akcji dostępne.
8. **Puste stany i ładowanie** — czytelne komunikaty, spinner, nie pusty ekran.
9. **Klawiatura** — kluczowe akcje dostępne przez Enter/Spatę i strzałki (np. reorder uli/korpusów), zgodnie z istniejącym kodem.
10. **Ciemny motyw** — wszystkie poprawki UI muszą być czytelne w obu motywach (jasnym i ciemnym), z zachowaniem istniejących roli kolorystycznych (zielone akcje primary, czerwone destructive, żółte/brązowe sekundarne, ciepłe brązowe dyktowanie).

## Gdzie stosować

Każdy spec per widok (`openspec/specs/ui-ux-*/`) określa, które z powyższych wytycznych dotyczą danego widoku, oraz dodaje wymagania i scenariusze specyficzne dla tego ekranu (telefon + laptop).
