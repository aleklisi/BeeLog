# Design: Grupowe akcje w pasiece towarowej

## Przepływ

1. Użytkownik otwiera akcje grupowe z widoku pasieki towarowej.
2. Widzi listę uli tej pasieki. Aktywne ule są zaznaczone, a nieaktywne odznaczone. Może zmienić zaznaczenie; liczba zaznaczonych uli jest stale widoczna.
3. Użytkownik wybiera jeden rodzaj akcji. Formularz pokazuje wspólne pola oraz pola indywidualne per ul wymagane dla pyłku, odkładu bez matki i miodobrania.
4. Przed zapisem system waliduje wszystkie pola. Nie rozpoczyna zapisów, jeśli wspólne dane lub którakolwiek wartość per ul jest niepoprawna.
5. Po zatwierdzeniu tworzy dokładnie jedną notatkę per wybrany ul. W trakcie zapisu pokazuje postęp, po czym podsumowanie zapisanych i nieudanych uli.
6. Akcja ponowienia obejmuje wyłącznie ule z błędem. Udane zapisy są oznaczone i nie są tworzone ponownie.

## Zapis i formaty

- **Karmienie:** wspólna data, typ, dodatnia ilość i jednostka dla wszystkich uli; zapis zgodny z `[BeeLog karmienie v1]`, tag `karmienie`.
- **Pobranie pyłku:** wspólna data i ilość w gramach osobno dla każdego ula; zapis zgodny z `[BeeLog pylek v1]`, `pollenCollection == true` i tagiem `pylek`.
- **Leczenie:** wspólny rodzaj zabiegu, daty/zakres i parametry; zapis zgodny z `[BeeLog leczenie v1]`, `varroaTreatment == true` i tagiem `leczenie`.
- **Zsypaniec, odkład bez matki, ścinanie mateczników, miodobranie:** zwykła notatka akcji ula z `[BeeLog akcja ula]`, datą, autorem oraz typem akcji. Liczba ramek per ul występuje dla odkładu bez matki i miodobrania.
- Wspólne pola są zbierane raz i kopiowane do treści notatek. Wartości per ul waliduje się i zapisuje z właściwym ulem.

## Błędy, offline i spójność

- Zapis per ul jest niezależny. Nie ma gwarancji atomowości całej grupy, a interfejs nie obiecuje wycofania już zapisanych notatek.
- Identyfikator próby zapisu w stanie sesyjnym przypisuje wynik do ula. Ponowienie błędów nie powtarza udanych zapisów w ramach bieżącego przepływu.
- Przy utracie połączenia interfejs zachowuje szkic i stan wyników zgodnie z istniejącym zachowaniem notatek/offline; po synchronizacji potwierdza wynik zapisu.
- Zapis używa istniejących uprawnień notatek danego ula. Dostęp do pasieki i uli sprawdza istniejący model współdzielenia.

## Obszary Grill me

- **Zachowanie i przepływ:** wybór ula i akcji jest jawny; walidacja całej partii zapobiega rozpoczęciu częściowej pracy z błędnymi wartościami.
- **Dane i Firestore:** każda czynność pozostaje zwykłą notatką w `hives/{hiveId}/notes`; brak nowej kolekcji, indeksu i pola pasieki.
- **Uprawnienia:** zapisy wykonuje bieżący użytkownik do notatek uli w ramach istniejących uprawnień; nie rozszerza dostępu do ula przez sam wybór w grupie.
- **Brzegi i błędy:** pusta selekcja blokuje zapis; liczby muszą być dodatnie; błędy są per ul; retry dotyczy tylko błędów.
- **Offline, mobile i motywy:** formularz i lista mieszczą się na wąskim ekranie, mają stany fokus/klawiaturę, tekst PL/EN oraz kolory jasne/ciemne. Wymaga sprawdzenia kolejki zapisów offline przy implementacji.
- **Wydajność/koszt:** lista używa uli już dostępnych w widoku lub istniejącego strumienia pasieki; bez odczytów notatek do utworzenia wpisów. Zapis wykonuje jedną operację notatki na wybrany ul.
- **Testy:** czysta walidacja i formatowanie per akcja w testach Elm; E2E wyboru uli, walidacji, wyników częściowych, ponowienia i widoczności wyłącznie w pasiece towarowej.
