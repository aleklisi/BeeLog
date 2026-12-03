# Projekt techniczny: Niezależne przypisywanie startera i finishera z obsługą konfliktów i danymi pod Trello

## Architektura i Przepływ Danych

1. **Niezależność stanu a zasoby**:
   - Model serii hodowlanej (Domain model w Elm / Firebase) rozdziela akcje aktualizacji stanu serii od przypisania zasobów (`starterId`, `finisherId`).
   - Użytkownik może edytować przypisanie zasobów w dowolnym momencie bez wpływu na pole `state` lub `stage` serii.

2. **Algorytm detekcji konfliktów**:
   - Dla każdego startera i finishera wyznaczany jest przedział czasu zajętości (`startDate` do `endDate`) na podstawie harmonogramu serii hodowlanej.
   - Konflikt występuje, gdy dwa przedziały `[StartA, EndA]` i `[StartB, EndB]` nakładają się w sposób inny niż styk w tym samym dniu:
     - Nakładanie z konfliktami: `StartA < EndB` oraz `EndA > StartB` (standardowe nakładanie przedziałów).
     - **Wyjątek Handover (Ciągłość)**: Jeśli `EndA == StartB` lub `EndB == StartA`, okresy te stykają się dokładnie w tym samym dniu. Ten jeden dzień wspólny jest dozwolony (poprzednia seria zwalnia zasób rano/w ciągu dnia, nowa może go zająć w tym samym dniu). W takim przypadku konflikt nie jest zgłaszany.
   - System wyświetla wyraźne ostrzeżenie w UI przed zatwierdzeniem przypisania zasobu w przypadku wykrycia niedozwolonego konfliktu.

3. **Struktura danych dla Trello Export**:
   - Dane o przypisanych zasobach, ich terminach oraz ewentualnych ostrzeżeniach o konfliktach są agregowane w czytelnym formacie JSON / obiektowym, gotowym do użycia w module integracji z Trello (generowanie opisu karty, checklisty oraz etykiet).

## Zmiany w warstwie UI / Elm
- Formularz edycji serii / zasobów w `QueenRearing` umożliwia zmianę starterów/finisherów z walidacją w czasie rzeczywistym.
- Wyświetlanie banerów ostrzegawczych w przypadku prób przypisania zajętego zasobu.
