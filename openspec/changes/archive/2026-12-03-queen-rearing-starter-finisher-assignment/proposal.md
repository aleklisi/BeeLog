# Propozycja: Niezależne przypisywanie startera i finishera bez zmiany stanu serii z ostrzeganiem o konfliktach i eksportem do Trello

## Dlaczego

Obecnie przypisanie lub zmiana startera i finishera dla serii wychowu matek byva powiązana ze stanem serii lub brakuje elastyczności, co utrudnia planowanie, gdy pszczelarz chce z wyprzedzeniem przypisać zasoby (stymulator/starter/finisher) bez modyfikowania aktualnego etapu (stanu) serii. Ponadto brak walidacji konfliktów (podwójnego zajęcia tego samego startera lub finishera w tym samym terminie) prowadzi do błędów, z wyjątkiem sytuacji, gdy jedna seria kończy użycie zasobu dokładnie w dniu, w którym druga je rozpoczyna. Taka struktura danych i walidacja powinny stanowić solidną bazę do późniejszego eksportu kompletnych danych o zasobach do ticketów w Trello.

## Co się zmienia

- **Niezależne przypisywanie zasobów**: Umożliwienie przypisania, zmiany lub usunięcia startera i finishera dla serii wychowu matek w dowolnym momencie bez wymuszania zmiany stanu (etapu) tej serii.
- **Harmonogram i założenie terminów**: Przyjęcie, że przekładania (grafting) i kluczowe daty serii odbywają się zgodnie z zaplanowanym harmonogramem kalendarzowym.
- **Ostrzeganie o konfliktach zajętości**:
  - Wykrywanie nakładania się przedziałów czasowych użycia startera lub finishera między różnymi seriami wychowu.
  - Wyświetlanie ostrzeżeń o podwójnym zajęciu zasobu w tym samym terminie.
  - **Zasada ciągłości (Handover)**: Zezwolenie na natychmiastowe kolejne użycie zasobu bez konfliktu, jeśli jedna seria kończy użycie startera/finishera dokładnie w tym samym dniu, w którym druga seria rozpoczyna jego użycie.
- **Baza pod eksport do Trello**: Przygotowanie modelu danych i struktury informacji o przypisanych starterach, finisherach, terminach oraz statusie konfliktów jako gotowego źródła danych do przyszłego eksportu i synchronizacji z ticketami w Trello.

## Wpływ

- Zmieniana specyfikacja: `queen-rearing`.
- Model danych serii hodowlanych oraz zarządzanie zasobami starterów/finisherów.
- Interfejs użytkownika w module wychowu matek (widok serii i zarządzanie zasobami).
