# Zadania: Niezależne przypisywanie startera i finishera z obsługą konfliktów i eksportem do Trello

- [ ] Zaktualizować model danych i dekodery w Elm/backendzie dla niezależnego przypisywania `starterId` i `finisherId` bez zmiany stanu serii.
- [ ] Zaimplementować logikę obliczania przedziałów czasowych zajętości starterów i finisherów dla serii hodowlanych.
- [ ] Zaimplementować algorytm walidacji konfliktów z uwzględnieniem wyjątku ciągłości w tym samym dniu (`EndA == StartB`).
- [ ] Dodać powiadomienia i ostrzeżenia w UI o próbie podwójnego zajęcia startera lub finishera.
- [ ] Przygotować ustrukturyzowany model danych zasobów i harmonogramu jako fundament pod przyszły eksport do ticketów Trello.
- [ ] Dodać testy jednostkowe w Elm weryfikujące wykrywanie konfliktów oraz wyjątek handover w tym samym dniu.
- [ ] Zaktualizować oficjalną specyfikację `queen-rearing` w katalogu `openspec/specs/queen-rearing/spec.md`.
