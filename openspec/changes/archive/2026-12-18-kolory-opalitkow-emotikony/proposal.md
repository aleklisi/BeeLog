# Proposal: Emotikony przy kolorach opalitków, nowy kolor czarny i "❗Brak matki"

## Why

Dziś nazwy kolorów opalitka matki wyświetlane są bez emotek (np. sam napis "Zielony"), przez co w karcie uła, detaliach uлика weselnego, modalach i zasobach hodowlanych kolor słabo wyróżnia się w interfejsie. Opcja braku opalitka ("Nie / Czarny opalitek") miesza dwa stany — brak opalitka i kolor czarny — a jej brzmienie nie oddaje rzeczywistego znaczenia w kontekście hodowli (brak matki). Użytkownik chce:
- emotkę przy każdym kolorze opalitka wszędzie tam, gdzie kolor się pojawia (np. "🟢 Zielony" zamiast "Zielony"),
- dodanie koloru czarnego jako osobnej opcji opalitka,
- zmianę opcji "Nie / Czarny opalitek" na "❗Brak matki".

## What Changes

- Wszystkie wyświetlanie nazw kolorów opalitka ("Biały", "Żółty", "Czerwony", "Zielony", "Niebieski") w języku polskim i angielskim poprzedzone są emotką danego koloru (⚪, 🟡, 🔴, 🟢, 🔵), zentralizowane w mapie i18n (`I18n.Common`) z fallbackiem `chainLocalize`, więc pokryte są widoki: karta uła towarowego (`PasieczyscoTowarowe`), detale uła (`HiveDetail`), detale uлика weselnego (`UlikDetail`), podsumowanie operacyjne uлика, modale (`Modals`) oraz zasoby hodowlane (`QueenRearingResources.markingColorLabel`).
- Nowa opcja koloru "Czarny" ("⚫ Czarny" / "⚫ Black") dodana do selektorów koloru opalitka w widokach uła towarowego, uлика weselnego i modali, oraz do listy kolorów w formularzu zasobów hodowlanych.
- Opcja braku opalitka "Nie / Czarny opalitek" zmieniona na "❗Brak matki" (PL) / "❗ No queen" (EN).
- Tekst zrzutu stanu ula (`Hive.Snapshot.opalitText`) również otrzymuje emotkę przy kolorze.
- Etykiety i mapy i18n PL/EN, testy Elm (`LanguageTest`) i E2E zaktualizowane o nowe napisy.
- Brak nowych pól modelu, kolekcji, indeksów ani zmian w `firestore.rules` — zmiana wyłącznie prezentacyjna i i18n.

## Capabilities

### New Capabilities
- `kolory-opalitkow-emotikony`: wyświetlanie kolorów opalitków z emotkami, opcja koloru czarnego i etykieta "❗Brak matki" zamiast "Nie / Czarny opalitek".

### Modified Capabilities
- `I18n.Common` (PL/EN): mapy kolorów opalitków i etykieta braku matki.
- `I18n.HiveDetail` (EN): etykieta braku opalitka.
- `frontend/src/Views/HiveDetail.elm`, `frontend/src/Views/UlikDetail.elm`, `frontend/src/Views/Modals.elm`: nowa opcja "Czarny" w selektorach koloru.
- `frontend/src/Views/QueenRearingResources.elm`: `markingColorLabel` oraz lista kolorów formularza.
- `frontend/src/Hive/Snapshot.elm`: emotka przy kolorze w tekście zrzutu.
- Testy: `frontend/tests/LanguageTest.elm`, E2E (`cross-view-data-sync.spec.js`, `ulik-detail.spec.js`).

## Impact

- `frontend/src/I18n/Common.elm` — gałęzie PL i EN.
- `frontend/src/I18n/HiveDetail.elm` — gałąź EN.
- `frontend/src/Views/HiveDetail.elm:256-260`, `frontend/src/Views/UlikDetail.elm:263-267`, `frontend/src/Views/Modals.elm:634-638` — selektory koloru.
- `frontend/src/Views/QueenRearingResources.elm:484-503` i selektor formularza (ok. linia 107).
- `frontend/src/Hive/Snapshot.elm:113-118`.
- `frontend/tests/LanguageTest.elm`.
- `e2e/cross-cutting/cross-view-data-sync.spec.js:70`, `e2e/views/mating/ulik-detail.spec.js:52`.

## Decisions

1. **Centralna mapa i18n (1A):** kolory i emotki mapowane raz w `I18n.Common` (PL i EN); widoki korzystają przez istniejący fallback `chainLocalize` (`frontend/src/I18n.elm:99-118`), więc nie trzeba dotykać każdego widoku osobno po stronie tłumaczeń.
2. **Opcja czarnego opalitka (2A):** "Czarny" / "⚫ Czarny" dodana jako zwykła opcja koloru obok czterech istniejących; nie łączy jej się ze stanem braku opalitka.
3. **Brak matki zamiast braku opalitka (3A):** etykieta `value "false"` (brak opalitka) zmienia się z "Nie / Czarny opalitek" na "❗Brak matki" (PL) i "❗ No queen" (EN); semantyka pola `hasOpalit = False` nie zmienia się.
4. **Brak migracji danych (4A):** zmiana wyłącznie prezentacyjna; istniejące wartości kolorów w dokumentach pozostają bez zmian.
5. **Zasięg językowy (5A):** mapy dodawane w obu gałęziach (PL i EN), aby emotki pokazały się niezależnie od wybranego języka.

## Notes

Grill me — przegląd wymagany przed uznaniem specyfikacji za gotową do implementacji (patrz `openspec/templates/grill-me.md`). Wyniki i decyzje zapisane w `notes_and_questions.md`. Zmiana nie koliduje z `linia-matki-pszczeliej-ule-towarowe` ani z innymi zaimplementowanymi change.
