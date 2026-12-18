# Propozycja: Włączanie poławiania pyłku w pasiece towarowej (przełącznik per pasieka)

## Cel
Dodanie w ustawieniach pasieki towarowej (modal edycji pasieczyska) ticka **„Włącz poławianie pyłku”**. Gdy tick jest odznaczony, cała funkcjonalność poławiania pyłku — wprowadzona zmianą `polawianie-pylku-ule-towarowe` — jest ukryta dla tej pasieki: pola interwałów w modalu edycji, podwidok pasieki z wykresem, zakładka „Poławianie pyłku” w karcie ula, szybka akcja „Pobrano pyłek”, selektor poławiacza pyłku, alert `(!)` o opróżnieniu poławiacza oraz wpisy To-Do. Dane poławiania nie są kasowane — po ponownym zaznaczeniu ticka funkcjonalność wraca w niezmienionym stanie.

Zmiana jest deltą do `polawianie-pylku-ule-towarowe`: zastępuje jej wymagania „podwidok zawsze widoczny” i „pola interwałów zawsze w edycji pasieki” warunkową widocznością zależną od nowego pola pasieki. Implementuje się ją po domknięciu funkcjonalności z `polawianie-pylku-ule-towarowe` (albo bramkę dokłada się równolegle w trakcie jej wdrażania).

## Zakres zmian
1. **Nowe pole na dokumencie pasieki:** `pollenTrappingEnabled : Bool` (domyślnie `false` przy braku pola; brak migracji Firestore, tolerancyjny dekoder jak interwały z `polawianie-pylku-ule-towarowe`).
2. **Tick w modalu edycji pasieki towarowej** (`Views/Modals.elm`, `showEditApiaryModal`, wyłącznie gdy `apiaryType /= "trutowisko"`):
   - Etykieta **PL: „Włącz poławianie pyłku” / EN: „Enable pollen trapping”**, `data-testid="apiary-pollen-trapping-toggle"`.
   - Zapis przez istniejący przepływ edycji pasieki (`jsUpdateApiary`) razem z pozostałymi polami modala.
   - Tick **nie** występuje w modalu tworzenia pasieki — nowa pasieka powstaje z wyłączonym poławianiem.
3. **Pola interwałów opróżniania poławiacza** (dennicowy/powałkowy z `polawianie-pylku-ule-towarowe`) są renderowane w modalu edycji **tylko przy zaznaczonym ticku w szkicu formularza**; przy odznaczonym nie są renderowane, a ich zapisane wartości zostają zachowane.
4. **Bramka widoczności dla pasieki z `pollenTrappingEnabled == false`** (-pole włączające warunki per-ul z `polawianie-pylku-ule-towarowe`):
   - brak przycisku podwidoku „Poławianie pyłku” i wykresu zbiorów w widoku pasieki towarowej,
   - brak zakładki „Poławianie pyłku” (`PollenTab`) w karcie ula,
   - brak szybkiej akcji „Pobrano pyłek” w sekcji „Szybka notatka”,
   - brak selektora „Poławiacz pyłku” w zakładce „Ustawienia” karty ula,
   - brak alertu `(!)` opróżniania poławiacza na kartach uli pasieki i brak reguły pyłkowej w widoku „Do zrobienia”,
   - aplikacja nie ładuje zbiorów pyłku (`pollenCollection`) dla wyłączonej pasieki,
   - sensowny fallback widoku: gdy po wyłączeniu bieżący podwidok/zakładka wskazuje pyłek, renderowany jest podwidok „Ule” / zakładka „Stan ula i notatki”.
5. **Zachowanie danych i taga:** wyłączenie niczego nie kasuje (notatki pobrań `[BeeLog pylek v1]`, `pollenTrap`, `pollenTrapSince`, interwały). Tag notatek `pylek` pozostaje dostępny w selektorze i filtrze oraz na istniejących notatkach niezależnie od ticka.

## Poza zakresem
- Globalny przełącznik poławiania pyłku w Ustawieniach konta (decyzja: przełącznik jest per pasieka towarowa, w jej ustawieniach).
- Tick w modalu tworzenia pasieki.
- Kasowanie/resetowanie danych pyłkowych przy wyłączeniu oraz ukrywanie taga `pylek` i istniejących notatek pyłkowych.
- Uliki weselne i trutowiska (tick i cała funkcjonalność dotyczą wyłącznie pasiek towarowych).
- Zmiany w `firestore.rules` w tej zmianie — zapis nowego pola podlega dotychczasowym regułom dokumentu pasieki; koordynacja z `apiary-sharing-between-users` (lista `hasOnly` edytora) jest odnotowana w `design.md` jako nieblokująca.

## Decisions
1. **Domyślnie odznaczona — opt-in (1A):** Brak pola `pollenTrappingEnabled` w istniejącym dokumencie pasieki dekoduje się do `false`, bez migracji danych. Funkcjonalność poławiania jest ukryta, dopóki użytkownik nie zaznaczy ticka w edycji pasieki. Dane poławiania (notatki, typy poławiaczy, interwały) pozostają w Firestore i wracają po włączeniu. Odrzucone: domyślne włączenie (sprzeczne z ideą „Włącz poławianie pyłku” i zaskakujące dla nowych pasiek) oraz domyślne włączenie tylko przy `pollenTrap /= "brak"` w którymś ulu (dekoder zależny od listy uli, nieprzewidywalne stany).
2. **Zakres ukrycia — tag zostaje (2A):** Przy odznaczonym ticku ukrywane są wyłącznie powierzchnie poławiania pyłku: pola interwałów w modalu, podwidok pasieki z wykresem, zakładka `PollenTab`, szybka akcja „Pobrano pyłek”, selektor poławiacza, alert `(!)`, reguła To-Do oraz ładowanie zbiorów pyłku. Tag `pylek` („Pyłek”/„Pollen”) nadal występuje w selektorze tagów, filtrze listy notatek i jako chip na istniejących notatkach — notatki są ogólną funkcjonalnością, a ich historyczne wpisy pyłkowe nie znikają z głównej listy „Notatki”.
3. **Interwały ukryte, dane zachowane (3A):** Przy odznaczonym ticku pola interwałów opróżniania poławiacza dennicowego i powałkowego nie są renderowane w modalu edycji pasieki (widoczność podąża za stanem ticka w szkicu formularza). Zapis formularza przy wyłączonym poławianiu nie resetuje interwałów — po ponownym włączeniu ticka obowiązują wcześniej zapisane wartości.
4. **Tylko edycja pasieki (4A):** Tick występuje wyłącznie w modalu edycji pasieki towarowej (wzorem selektora metody warrozy `apiary-varroa-method`), nigdy dla trutowisk i nie w modalu tworzenia pasieki. Nowa pasieka towarowa powstaje z wyłączonym poławianiem; włączenie wymaga otwarcia edycji pasieki.
