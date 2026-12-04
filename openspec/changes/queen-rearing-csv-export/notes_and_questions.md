# Notatki i pytania — eksport CSV hodowli matek

## Potwierdzone decyzje
- Dwa osobne eksporty: „Serie matek” i „Zasoby hodowlane”; bez ZIP i bez nowej zależności.
- Sekcja „Eksport” w widoku Hodowli matek, z dwoma przyciskami i opisem zakresu.
- CSV: UTF-8 z BOM, separator `;`, cytowanie RFC 4180, CRLF, nagłówki w aktywnym języku, stała kolejność kolumn.
- Serie: 16 kolumn (numer, status, rasa/linia, ul reproduktorki, ramka, starter, finisher, przełożenie, transfer, izolacja, wygryzienie, graftCount, acceptedCount, emergedCount, listwa, Trello).
- Zasoby: 16 kolumn (typ, id, ul, nazwa, rasa, linia, kolor/numer opalitka, status aktywności matki reproduktorki, dostępność, ukończone serie, aktywna seria, numer ramki, larwy, kod NFC, link NFC).
- Nazwy plików: `beelog-hodowla-matek-serie-YYYY-MM-DD.csv` i `beelog-hodowla-matek-zasoby-YYYY-MM-DD.csv`, data lokalna.
- Pusty zbiór: przycisk nieaktywny z podpowiedzią; brak pliku z samym nagłówkiem.
- Pobieranie wyłącznie po stronie klienta (`Blob` + link `download`), bez serwera.
- Eksport zbiorczy ZIP jest poza zakresem.

## Rozstrzygnięte pytania
- Czy w eksporcie serii kolumna „rasa/linia” ma być jedną połączoną wartością, czy dwiema osobnymi kolumnami? Przyjęto jedną połączoną etykietę spójną z widokiem, ale Excel może preferować rozdzielenie.
- Czy eksport zasobów powinien zawierać także nieaktywne matki reproduktorki? Tak — eksport archiwalny zawiera osobną przetłumaczoną kolumnę statusu aktywności.
- Czy potrzebny jest eksport uwzględniający bieżące filtry listy serii (wyszukiwanie/status), czy zawsze pełny zestaw? Przyjęto pełny zestaw, aby uniknąć nieporozumień; można dodać później osobny wariant.

## Notatki implementacyjne
- Generator CSV powinien być czystym modułem Elm (np. `QueenRearing/Csv.elm`) przyjmującym listy rekordów i `Translations`, zwracającym `String`; bez HTML i portów, aby łatwo testować jednostkowo.
- Funkcja escapowania: jeśli pole zawiera `;`, `"`, `\r` lub `\n`, otocz je cudzysłowami i podwój wewnętrzne cudzysłowy. BOM dodawaj tylko raz, na początku pliku.
- Pobieranie: w `Main.elm` można dodać port `downloadCsv { fileName, content }`, a w `index.js` utworzyć `Blob` i link `download`. Alternatywnie użyć istniejącego mechanizmu pobierania, jeśli już istnieje.
- Nazwę pliku buduj z `model.currentDate`; przy pustej dacie użyj bezpiecznego fallbacku (np. dzisiejsza data z `currentDate` po wczytaniu) i nie przeliczaj przez `new Date().toISOString()`.
- Statusy tłumacz przez istniejące funkcje etykiet w `QueenRearing.Domain`/`I18n`, aby uniknąć duplikacji mapowań.
- Puste wartości `Maybe` mapuj na `""`; nie wypisuj `Nothing`.
- Testy E2E pobrania wymagają obsługi zdarzenia `download` w Playwright; parsowanie CSV można zrobić prostym splitterem respektującym cudzysłowy.
- Uważaj na podwójne escapowanie: buduj wiersz z już escapowanych pól i łącz je separatorem, bez ponownego cytowania całego wiersza.

## Grill me — wynik przeglądu przed implementacją

- **Zachowanie i przepływ:** potwierdzono dwa niezależne eksporty pełnych zbiorów oraz brak ZIP; wymagania weryfikują widoczność, pusty stan i oddzielne pliki.
- **Dane i Firestore:** źródłem są istniejące `QueenRearingData` i powiązania po identyfikatorach w `frontend/src/Types/QueenRearing.elm`; eksport jest tylko do odczytu, bez zmian modelu ani reguł Firestore.
- **Uprawnienia i prywatność:** dane są eksportowane wyłącznie jawnie przez zalogowanego użytkownika w przeglądarce; nie dodaje się endpointu ani nowego udostępniania danych.
- **Błędy i przypadki brzegowe:** rozstrzygnięto puste kolekcje, brakujące powiązania, puste wartości, brak Trello i datę modelu przed aktywacją akcji.
- **Offline, PWA, urządzenia i motywy:** eksport korzysta z już załadowanych danych; przyciski zachowują obsługę klawiatury, min. 44 px oraz style jasne/ciemne. Nie zmienia się cache ani przepływ offline.
- **Wydajność i koszt:** generowanie jest lokalne i nie wykonuje dodatkowych odczytów ani zapisów; ryzyko pamięci przy bardzo dużych zbiorach ograniczono do typowych rozmiarów danych aplikacji.
- **Testy i kryteria akceptacji:** wymagania mają scenariusze WHEN/THEN; pokrywają format, mapowanie, tłumaczenia, nazwy plików, parsowanie pobrań i pusty stan.
- **Fakty sprawdzone w repozytorium:** statusy serii pochodzą z `QueenRearing.Domain.BatchStatus`, a dane zasobów z `frontend/src/Types/QueenRearing.elm`; `model.currentDate` jest dostarczane przez istniejący port daty w `frontend/src/Main.elm`.
- **Decyzje użytkownika:** brak nierozstrzygniętych pytań blokujących; trzy pytania zapisane wyżej mają potwierdzone odpowiedzi i są odzwierciedlone w propozycji oraz specyfikacji.
