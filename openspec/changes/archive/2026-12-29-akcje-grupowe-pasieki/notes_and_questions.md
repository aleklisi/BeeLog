# Grill me — notatki i pytania (`akcje-grupowe-pasieki`)

## Fakty AI-resolvable (źródła w repozytorium)

- Istniejące akcje ula zapisują notatki znacznikiem `[BeeLog akcja ula]`; akcje z liczbą ramek obejmują odkład bez matki i miodobranie: `openspec/changes/archive/2026-12-14-akcje-ule-towarowe/specs/akcje-ule-towarowe/spec.md`.
- Karmienie zapisuje `[BeeLog karmienie v1]` i tag `karmienie`: `openspec/changes/feeding-and-wintering/specs/feeding-and-wintering/spec.md`.
- Pyłek zapisuje `[BeeLog pylek v1]`, `pollenCollection == true` i tag `pylek`: `openspec/specs/polawianie-pylku-ule-towarowe/spec.md`.
- Leczenie zapisuje `[BeeLog leczenie v1]`, `varroaTreatment == true` i tag `leczenie`: `openspec/specs/zwalczanie-warrozy-ule-towarowe/spec.md`.
- Istniejące zapisy notatek uli są objęte uprawnieniami i ścieżkami Firestore opisanymi w `openspec/specs/hives/spec.md` oraz `openspec/specs/firestore-access-control/spec.md`.

## Decyzje (potwierdzone przez właściciela)

1. Aktywne ule są zaznaczone domyślnie; użytkownik może odznaczać i zaznaczać pojedyncze ule.
2. Zsypaniec zapisuje osobną notatkę w każdym wybranym ulu bez wskazywania ula źródłowego i docelowego.
3. Zakres obejmuje karmienie, Zsypaniec, pyłek, leczenie, odkład bez matki, ścinanie mateczników i miodobranie.
4. Liczba ramek przy odkładzie bez matki i miodobraniu jest podawana osobno dla każdego ula.
5. Zapis jest niezależny per ul; interfejs pokazuje podsumowanie i pozwala ponawiać błędy.

## Ocena checklisty Grill me

- **Zachowanie i przepływ:** lista z domyślnym wyborem, pojedynczy typ akcji, wspólne pola i parametry per ul; walidacja przed zapisem.
- **Model danych i Firestore:** istniejące notatki w podkolekcji ula; bez nowych kolekcji i nowych pól dokumentów. Ilości per ul pozostają w treści istniejącej notatki danego typu.
- **Uprawnienia i bezpieczeństwo:** zapis wyłącznie do notatek wybranych uli, z użyciem istniejących uprawnień bieżącego użytkownika; sama funkcja nie nadaje dostępu do cudzych uli.
- **Przypadki brzegowe i błędy:** pusta selekcja blokuje zapis; wszystkie wartości liczbowe są walidowane; wyniki i retry są per ul; brak transakcyjności partii jest jawny.
- **Offline, mobile i tryb ciemny:** wymagane PL/EN, fokus, klawiatura, ciemny motyw i przewijanie na małym ekranie. Zachowanie offline wymaga weryfikacji przy implementacji i jest pokryte zależnością od istniejącego zapisu notatek.
- **Wydajność i koszt:** zapis wykonuje jedną operację na wybrany ul; nie odczytuje historii notatek. Widok korzysta z istniejącej listy/strumienia uli pasieki.
- **Testy i kryteria akceptacji:** wymagane testy walidacji/formatowania oraz E2E częściowego błędu i retry; checklista testowalna w scenariuszach specyfikacji.

## Otwarte pytania

- Brak pytań blokujących. Implementacja ma zweryfikować zachowanie kolejkowania offline i ograniczenia liczby operacji Firestore; właściciel: implementujący, wpływ: obsługa postępu i retry, nie blokuje rozpoczęcia implementacji.

## Definition of done

- Wymagania mają scenariusze WHEN/THEN/AND.
- Decyzje produktowe z Grill me odzwierciedlono w `proposal.md` i `spec.md`.
- Checklistę obszarów oraz nieblokujące kwestie implementacyjne zapisano powyżej.
- `make test_openspec` PASS (89/89, tryb strict); `#TO_REVIEW` zdjęty.
