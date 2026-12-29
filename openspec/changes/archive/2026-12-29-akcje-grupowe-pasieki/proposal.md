# Propozycja: Grupowe akcje w pasiece towarowej (`akcje-grupowe-pasieki`)

## Dlaczego

Właściciel pasieki musi obecnie powtarzać karmienie, leczenie, pobranie pyłku i podobne czynności w każdej karcie ula. Grupowy formularz pozwoli wybrać ule raz, ustawić wspólne dane czynności, uzupełnić wartości indywidualne tam, gdzie się różnią, i zapisać osobną notatkę w każdym ulu.

## Zakres

- Sekcja „Akcje grupowe” w widoku pasieki towarowej, z listą uli i aktywnymi zaznaczonymi domyślnie. Użytkownik może zmieniać zaznaczenie przed zapisem.
- Akcje: karmienie (ten sam typ pokarmu i porcja dla wszystkich), Zsypaniec, pobranie pyłku (ilość w gramach per ul), zabieg leczenia (te same dane zabiegu dla wszystkich), odkład bez matki (liczba ramek per ul), ścinanie mateczników i miodobranie (liczba ramek per ul).
- Każdy zapis tworzy właściwą dla typu czynności notatkę w każdym wybranym ulu przez istniejący mechanizm i format.
- Użytkownik widzi wynik per ul. Błąd jednego zapisu nie anuluje pozostałych; można ponowić zapisy błędne bez powielania już udanych notatek.
- UI obsługuje PL/EN, klawiaturę, ciemny motyw i małe ekrany.

## Poza zakresem

- Trutowiska i uliki weselne.
- Jedna wspólna notatka w pasiece lub powiązania między ulami dla Zsypańca.
- Inne nowe typy czynności, nowe kolekcje Firestore i zmiany w regułach Firestore.
- Zmiana pojedynczych formularzy akcji na karcie ula.

## Decisions

1. **Lista uli (potwierdzone):** aktywne ule są domyślnie zaznaczone; użytkownik może zaznaczać i odznaczać ule indywidualnie. Lista pokazuje liczbę wybranych uli.
2. **Zsypaniec (potwierdzone):** zapisuje osobną notatkę w każdym wybranym ulu. Nie rejestruje relacji źródło–cel.
3. **Zakres czynności (potwierdzone):** obejmuje karmienie, Zsypaniec, pobranie pyłku, zabieg leczenia, odkład bez matki, ścinanie mateczników i miodobranie. Odkład bez matki oraz miodobranie mają liczbę ramek osobno dla każdego ula.
4. **Częściowy błąd (potwierdzone):** każdy ul jest zapisywany niezależnie; UI pokazuje sukcesy i błędy oraz umożliwia ponowienie tylko nieudanych zapisów.
5. **Powiązanie wpisów (proponowane):** używane są istniejące markery, tagi i flagi pomocnicze dla karmienia, pyłku, leczenia oraz akcji ula. Ułatwia to wyświetlanie historii w istniejących zakładkach i podsumowaniach.

## Możliwe rozszerzenia później

- Przegląd ula i notatka tekstowa dla wielu uli mogą być użyteczne jako kolejne akcje grupowe, ale nie są częścią tej zmiany.

## Wpływ

- Nowa capability `akcje-grupowe-pasieki` oraz UI i stan formularza w widoku pasieki towarowej.
- Ponowne użycie istniejących formatterów/zapisów notatek, w tym `[BeeLog karmienie v1]`, `[BeeLog pylek v1]`, `[BeeLog leczenie v1]` i `[BeeLog akcja ula]`.
- Bez nowych kolekcji Firestore i zmian `firestore.rules`.
