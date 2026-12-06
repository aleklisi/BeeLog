# Proposal

## Why

Obecny model stanów ulika weselnego (`mating-apiaries`) przechodzi bezpośrednio z matecznika `(M)` do matki nieunasiennionej `(N)` oraz z `(M)`/`(N)` do matki unasiennionej `(UNC)` wyłącznie ręcznie, bez rozróżnienia sytuacji, w której termin wygryzienia lub termin unasiennienia już minął, ale użytkownik nie potwierdził jeszcze faktycznego stanu. Prowadzi to do rozmycia informacji o tym, czy matka „potencjalnie” się wygryzła / unasienniła, i utrudnia interpretację osi czasu oraz alertów.

## What Changes

- Dodanie dwóch nowych stanów ulika weselnego: `(PNU)` — potencjalnie nieunasienniona oraz `(PUNC)` — potencjalnie unasieniona czerwiąca.
- Automatyczne (sterowane datą) wejście w `(PNU)`, gdy ulik jest w stanie `(M)`, a osiągnięty zostanie oczekiwany termin wygryzienia.
- Automatyczne wejście w `(PUNC)`, gdy ulik jest w stanie `(N)` lub `(M)` (a także z `(PNU)`), a osiągnięty zostanie oczekiwany termin unasiennienia.
- Z `(PNU)` można przejść do wszystkich stanów dostępnych obecnie z `(N)` (czyli `(UNC)`, `(B)`, `(P)`) oraz dodatkowo potwierdzić `(N)`.
- Z `(PUNC)` można przejść do wszystkich stanów dostępnych obecnie z `(UNC)` (czyli `(B)`, `(P)`) oraz dodatkowo potwierdzić `(UNC)`.
- Zachowanie dotychczasowych ręcznych przycisków przejść obok nowych (bez zastępowania istniejących ścieżek).
- Nowe stany otrzymują własne kolory na osi czasu i przyciskach zmiany stanu, spójne z zasadami `ui-theme-colors`; obsługa PL/EN, tryb jasny/ciemny, historia zmian oraz liczniki stanów.
- **BREAKING** dla konsumentów deserializujących stan ulika: nowe wartości `pnu` i `punc` muszą być rozpoznawane przez dekoder/helpery, a nieznane wartości nadal bezpiecznie mapowane na domyślny stan.

## Decisions

1. Wejście w `(PNU)` i `(PUNC)` jest automatyczne i sterowane datą (`currentDate` + oczekiwane terminy), a nie ręczne.
2. Dotychczasowe ręczne przyciski przejść (np. `(M)→(N)`, `(N)→(UNC)`) pozostają obok nowych ścieżek.
3. `(PNU)` po osiągnięciu terminu unasiennienia samoczynnie przechodzi w `(PUNC)`, analogicznie do `(N)`.
4. Alert „wymaga uwagi” traktuje `(PNU)` jak `(N)` (zaległe unasiennienie, 30-dniowy termin), a `(PUNC)` jak `(UNC)` (bez zaległego alertu) — założenie spójności z istniejącymi regułami; do potwierdzenia przy implementacji.
5. Rozszerzenie CSV w `Performance.elm` o kolumny `PNU`/`PUNC` jest zmianą **BREAKING** dla zewnętrznych konsumentów; kolumny dopisywane są na końcu.

## Capabilities

### New Capabilities
<!-- none -->

### Modified Capabilities
- `mating-apiaries`: rozszerzenie maszyny stanów ulika weselnego o stany `(PNU)` i `(PUNC)`, automatyczne przejścia sterowane datą oraz nowe trasy przejść.
- `ui-theme-colors`: rozszerzenie wymagania spójności kolorów stanów ulików weselnych o nowe stany `(PNU)` i `(PUNC)` na osi czasu i przyciskach.

## Impact
- Affected specs: `mating-apiaries`, `ui-theme-colors`.
- Affected code: `frontend/src/Types/Core.elm` (`UlikState`), `frontend/src/Types/Helpers.elm` (`ulikStateToString`, `ulikStateLabel`, `ulikStateFromString`, `ulikStateShortLabel`, `getUlikState`), `frontend/src/Views/UlikDetail.elm` (`statusColors`, przyciski przejść, oś czasu), `frontend/src/Views/Trutowisko.elm` (alerty uwagi, oś czasu), `frontend/src/Views/ApiaryList.elm` i `frontend/src/Performance.elm` (liczniki stanów), `frontend/src/Main.elm` (handler `TransitionUlikState`, automatyczne przejścia przy zmianie `currentDate`), `frontend/src/I18n.elm` (etykiety), `frontend/src/Types/Decoders.elm` (dekodowanie stanu), testy `make elm_test` i `make e2e_test`.
- Affected data: zapisane w Firestore wartości `state` ulików weselnych; brak migracji wymaganej poza rozpoznaniem nowych wartości.