# Design: Podział I18n na moduły per widok

Zobacz `proposal.md` (Why, decyzje) i `specs/i18n-by-view-slices/spec.md` (wymagania).

## Context

Stan na 2026-12-12 (`frontend/src/I18n.elm`, 608 linii):

- alias `Translations` (linie 6–154): pole `localize` + **145 pól typowanych**; `translationsFor` (156–163) z dwoma jednolinijkowymi rekordami PL/EN; `localizeText` (165–471) z ~298 gałęziami `PL -> EN` (EN) i delegacją do `translatePolishError` (PL); błędy i prefiksy (474–604); `allTranslationValues` (606–608).
- Konsumenci: `Main.elm` (`translationsFor` w handlerze zapotrzebowania i w dyspozytorze widoku), wszystkie `Views/*.elm` przyjmują `Translations`, testy `LanguageTest` (kompletność przez `allTranslationValues`) i `TrutowiskoTest` (`translationsFor PL/EN`).
- Dwa mechanizmy tekstów współistnieją i oba migrują: pola typowane `t.<pole>` (104 z 145 używanych) oraz literale `t.localize "…"` (~400 wywołań; najwięcej: HiveDetail, Modals, UlikDetail). 41 pól dziś nieużywanych typowanie (m.in. wszystkie `varroa*`, błędy/wyniki zapotrzebowania, `directory*`) nadal obejmuje test kompletności przez `allTranslationValues`.
- Uwaga: część napisów trafia do `localize` dynamicznie (komunikaty błędów z warstwy walidacji, etykiety stanów ulików z helperów, powody wyników zapotrzebowania), więc właścicielem literalu jest widok, który go **renderuje**, nie moduł produkujący wartość.

## Goals / Non-Goals

**Goals:**

- Każdy widok o istotnym zasobie tekstów ma własny moduł `I18n/<View>.elm` z typem plastra, wartościami PL/EN i własnymi gałęziami `localize`; widok zależy wyłącznie od swojego plastra.
- Fasada `I18n.elm` spina całość (kompozycja, fallback lokalizacji, `translationsFor`, `allTranslationValues`) i jest jedynym miejscem składania.
- Kompletność inwentarza dowodzona skryptowo: każde dawne pole i każdy dawny literal mają dokładnie jednego właściciela.

**Non-Goals:**

- Żadna zmiana tekstów, kluczy ani mechanizmu `localize po literale PL` (migracja na klucze typowanych pól dla napisów dziś tylko w `localize` to osobny temat poza zakresem).
- Żadne tłumaczenie napisów dziś nieprzetłumaczonych (np. literale w `Views/QueenRearing.elm`/`QueenRearing/Domain.elm` wołane bez `localize` zostają jak są).
- Podział per język z fazy 9 `refactor-main-module-split` — zastępowany tą zmianą.

## Decisions

### D1. Plastry zagnieżdżone, fasada owija `localize` każdego plastra łańcuchem fallbacków

Każdy plaster jest rekordem `{ localize, isEnglish, <pola widoku> }`. Moduł per widok ustawia surowe `localize<View>` (tylko własne gałęzie; PL = identyczność, poza delegacją błędów z D3). Fasada przy składaniu nadpisuje `localize` plastra owinięciem:

```
wrapped value =
    primary value |> if unchanged then Common.localize value
    |> if unchanged then Errors.localizeErrors value else id
```

Pierwsza gałąź zmieniająca napis wygrywa; brak trafienia zwraca wejście (dzisiejsza semantyka `_ ->`). Gałęzie o identycznym tłumaczeniu EN=PL (`"BeeLog 🐝"`, `"✕"`, `"!"`, `"i"`, `"Technical data"`) są nieszkodliwe: łańcuch kontynuuje i kończy na identyczności. Alternatywy odrzucone: płaski rekord składany w fasadzie pole-po-polu (patrz proposal, decyzja 1) oraz importowanie `Common` przez każdy moduł widoku (sprzężenie wszystkich plastrów ze sobą zamiast wyłącznie z fasadą).

### D2. Typ plastra mieszka w module plastra; typ złożony — w fasadzie

`I18n/HiveDetail.elm` eksportuje `type alias HiveDetailTranslations` itd. Nie powstaje `I18n/Translations.elm` (inaczej niż faza 9 splitu): żaden plaster nie odwołuje się do typu złożonego, więc warstwa typów jest zbędna i nie ma cykluingu. Moduł per widok importuje wyłącznie `Types.Core` (`Language`). Fasada importuje wszystkie plastry; widoki importują fasadę (dla `common`/małych widoków przez re-eksport typu `CommonTranslations`? — nie: moduły `Views/*` importują wprost `I18n.<View>` albo `I18n.Common` dla typu parametru, a `Main` importuje fasadę i przekazuje plastry `t.hiveDetail` itd.).

### D3. `Errors` = dzisiejsze funkcje błędów przeniesione 1:1

`I18n/Errors.elm` przejmuje bez zmian tekstów: `translatePolishError`, `translatePolishErrorPrefix` (w tym mapa kodów `auth/*` i `firestore/*`), `translateErrorPrefix` oraz dzisiejszą gałąź PL `localizeText` jako `localizeErrors : Language -> String -> String`. Importuje wyłącznie `Types.Core.Language`. Gałęzie błędów walidacji hodowli matek (dziś dominująca część `translatePolishError`) nie trafiają do plastra queen rearing, bo komunikaty renderują różne widoki przez wspólny łańcuch — właściciel jest jeden (`Errors`).

### D4. Mapa własności pól typowanych (145 pól + `localize`)

Reguły: pole używane przez jeden widok → jego plaster; używane przez ≥2 widoki albo shell → `Common`; czasowniki akcji (`add/save/cancel/delete/edit/remove/enabled`) i rzeczowniki ogólne → `Common` nawet przy jednym użyciu typowanym (te same słowa istnieją jako literale `localize` w wielu widokach); pole nieużywane → plaster semantycznego właściciela. Zadanie 1 weryfikuje mapę skryptem względem listy pól z aliasu (dokładnie raz każde pole).

| Plaster | Pola |
|---|---|
| `common` | `localize`, `isEnglish`, `back`, `settings`, `logout`, `mainNavigation`, `menu`, `toDo`, `add`, `save`, `cancel`, `delete`, `edit`, `enabled`, `remove`, `queen`, `noQueen`, `frameType`, `moveUp`, `moveDown`, `commercialApiaries`, `matingApiaries`, `queenRearing`, `moveMatingHive`, `loginTitle`, `loginDescription`, `loginButton`, `directoryTitle`, `directoryEmpty`, `directoryLoading`, `directoryError`, `profileNotFound` |
| `apiaryList` | `apiaries`, `addApiary`, `noApiaries`, `noCommercialApiaries`, `noMatingApiaries`, `commercialApiariesHeading`, `matingApiariesHeading`, `commercialHivesTotal`, `matingHivesTotal`, `noHivesShort`, `stateQueenless`, `stateCell`, `stateEmptyMatingHive`, `stateUnmated`, `stateMated`, `statePotentiallyUnmated`, `statePotentiallyMatedLaying` |
| `hiveDetail` | `hive` |
| `settings` | `account`, `appearance`, `signedInEmail`, `general`, `language`, `polish`, `english`, `darkMode`, `lightMode`, `sectionCommercial`, `enableCommercial`, `commercialHelp`, `frameTypes`, `frameTypesHelp`, `newFrameType`, `sectionMating`, `enableMating`, `matingHelp`, `ulikTypes`, `ulikTypesHelp`, `newUlikType`, `breedLines`, `breedLinesHelp`, `newBreedLine`, `hatchingMatingDays`, `hatchingMatingHelp`, `maxHistory`, `maxHistoryHelp`, `enableQueenRearing`, `queenRearingDefaults`, `graftCount`, `starterDuration`, `isolationDay`, `emergenceDay`, `publicProfile`, `publicProfileDescription`, `publicAddressSlug`, `displayName`, `descriptionMarkdown`, `descriptionCharCount`, `addressText`, `phoneOptional`, `choosePhoto`, `removePhoto`, `photoPreview`, `publishProfile`, `previewPublicPage`, `copyPublicLink`, `confirmSlugChangeTitle`, `confirmSlugChangeText`, `confirmSlugChangeButton`, `cancelButton`, `deleteProfile`, `slugHelper`, `enableVarroaMonitoring`, `varroaMonitoringHelp`, `varroaMonitoringDisabledHelp` |
| `matingApiary` | `zapotrzebowanie`, `liczbaMatek`, `rasaLiniaMatki`, `grupaPoTrutowiskach`, `szukajUlikiMateczniki`, `szukajMatkiCzerwi`, `uwzglednijPunc`, `btnWyszukaj`, `bladLiczbaMatekWymagana`, `bladLiczbaMatekDodatnia`, `bladTrybWyszukiwaniaWymagany`, `wynikZapotrzebowania`, `wynikGrupa`, `wynikRazem`, `wynikBrakDopasowan`, `addMatingHive`, `filterState`, `allStates` |
| `commercialHives` | `hives`, `noHives`, `addHive`, `varroaMonitoring`, `varroaChart`, `varroaHives`, `varroaSelectHive`, `varroaAllHives`, `varroaRefresh`, `varroaNewMeasurement`, `varroaInsertionDate`, `varroaRemovalDate`, `varroaMiteCount`, `varroaBeeCount`, `varroaNotes`, `varroaSaveMeasurement`, `varroaNoMeasurements`, `varroaAddFirst`, `varroaLoading`, `varroaSelectAll` |
| `ulikDetail` | `matingHives` |
| `modals` | — (same gałęzie `localize`, zero pól typowanych własnych) |

### D5. Mapa własności gałęzi `localizeText` (właściciel = widok renderujący)

Inwentaryzacja z wywołań `t.localize` w plikach (2026-12-12; pełną listę literali per właściciel sporządza zadanie 1 skryptem z dzisiejszego `I18n.elm` i weryfikuje brak duplikatów):

| Właściciel | Źródło literali |
|---|---|
| `I18n/HiveDetail.elm` | `Views/HiveDetail.elm` (notatki, ramka pracy, korpusy, dane techniczne) |
| `I18n/Modals.elm` | `Views/Modals.elm` (formularze pasiek/uli/ulików, eksport oceny hodowlanej) |
| `I18n/UlikDetail.elm` | `Views/UlikDetail.elm` + etykiety stanów/powodów renderowane tamże |
| `I18n/MatingApiary.elm` | `Views/Trutowisko.elm` (lista ulików, oś czasu, zapotrzebowanie; błędy zapotrzebowania ustawiane w `Main`, renderowane tu) |
| `I18n/CommercialHives.elm` | `Views/PasieczyskoTowarowe.elm` (lista uli + podwidok warrozy) |
| `I18n/Settings.elm` | `Views/Settings.elm` |
| `I18n/Common.elm` | `Views/Header.elm`, `Login`, `Notifications` (dynamiczne `err`/`succ`), `ApiaryList` (3 literale), `Todo`, zgody/prywatność, kolory opalitków i inne literale współdzielone/`Tak`/`Nie`, literale producentów spoza widoków a renderowane w małych widokach |
| fasada (przejściowo) | gałęzie jeszcze-nie-przeniesione — znikają wraz z ostatnią fazą plastra |

Literale, które dziś są gałęziami `localizeText`, a nie ma dla nich żadnego wywołania `t.localize` w plikach widoków (martwe gałęzie albo produkowane dynamicznie), inwentaryzacja przydziela właścicielowi semantycznemu i odnotowuje; żadna gałąź nie znika bez śladu.

### D6. Kolejność faz i strategia przejściowa

Faza 1 tworzy `Common`+`Errors` i łańcuch fallbacków w fasadzie, przy czym pozostałe plastry mieszkają jeszcze płasko w fasadzie (API widoków bez zmian). Każda kolejna faza przenosi jeden plaster w pełni: typ+warości+gałęzie do nowego modułu, pole plastra do `Translations`, sygnaturę widoku na typ plastra, przekazanie w `Main`. Kompilator wymusza kompletność (brak pola = błąd typu w składaniu). Ostatnia faza usuwa resztki płaskie z fasady (cel <200 linii) i dopisuje test równoważności. Kolejność plastrow wg wolumenu/ryzyka: `HiveDetail` → `Modals` → `UlikDetail` → `MatingApiary` → `Settings` → `ApiaryList` → `CommercialHives`.

## Risks / Trade-offs

- [Zgubienie/duplikat gałęzi `localizeText` przy przenoszeniu ~298 literali] → inwentarz literal→właściciel z zadania 1, weryfikacja skryptowa suma zbiorów = zbiór wyjściowy przed każdą fazą oraz test równoważności (D6, faza ostatnia).
- [Zmiana wyniku dla literalu istniejącego w kilku widokach przez kolejność fallbacków] → właściciel główny wygrywa przed `Common`/`Errors`; duplikaty między plastrami zakazane inwentarzem, więc kolejność jest deterministyczna i zgodna z dzisiejszym jednym `case`.
- [Konflikt merge z `refactor-model-by-views` i zmianami funkcjonalnymi edytującymi sygnatury `Views/*`] → nie prowadzić równolegle na tych samych plikach; zmiany funkcjonalne najpierw, plaster przejmuje już nowy kod (jak dla splitu `Main`).
- [Naming: polska nazwa pliku `PasieczyskoTowarowe` vs moduł `CommercialHives`] → nazwa modułu I18n podąża za angielską konwencją istniejących modułów domenowych (`MatingApiary` dla `Views/Trutowisko.elm`); mapowanie nazwa↔widok jest w tabeli D5 i niesie sedno, nie nazwa pliku.

## Migration Plan

1. Zadanie 0: koordynacja — oznaczyć fazę 9 `refactor-main-module-split` jako zastąpioną tą zmianą (jej proposal/design/tasks/spec), bez ruszania kodu.
2. Zadanie 1: inwentaryzacja (pola D4 × lista 145, literale D5 × gałęzie `localizeText`) z raportem skryptowym zapisanym w change; rozjazdy mapy poprawiane w change przed kodem.
3. Fazy 1–8 wg D6, po każdej: `make elm_test` + `make e2e_test` zielone, gałąź/PR per faza; rollback = revert pojedynczej fazy (fasada w każdej fazie jest kompletna).
4. Faza ostatnia: cleanup fasady + test równoważności `localize` na korpusie literali + `make all_test`; archiwizacja zmiany synchronizuje capability `i18n-by-view-slices` do `openspec/specs/`.

## Open Questions

Brak pytań blokujących. Nazewnictwo modułów (`CommercialHives` vs nazwa widoku) jest decyzją projektową D5 i nie zmienia wymagań.
