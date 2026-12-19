# Proposal: Zakładki widoku głównego i ustawień w karcie ulika weselnego

## Why

Karta ulika weselnego (`UlikDetailView`) obecnie używa jednej zwijanej sekcji „Ustawienia" (`specs/collapsible-hive-settings`). Karta ula towarowego (`HiveDetailView`) używa paska zakładek z widokiem głównym i osobną zakładką „Ustawienia" (`specs/commercial-hive-detail-tabs`). Hodowcy oczekują tego samego modelu dla ulików weselnych: jeden pasek zakładek, domyślny widok główny (oś czasu, stan, akcje, podsumowanie, historia) oraz osobna zakładka „Ustawienia" z polami konfiguracyjnymi, bez zwijanej sekcji.

## What Changes

- W `UlikDetailView` pasek zakładek z dwiema zakładkami: „Widok główny" (domyślna, aktywna po otwarciu karty) i „Ustawienia". Renderowana jest wyłącznie treść aktywnej zakładki.
- Zakładka „Widok główny" zawiera dotychczasową zawartość operacyjną: oś czasu cyklu matki, aktualny stan, przyciski zmian stanu, podsumowanie dat/opalitka i historię zmian ułika.
- Zakładka „Ustawienia" zawiera dotychczasowe pola z sekcji „Ustawienia": nazwa/typ ułika, daty wygryzienia i unasiennienia, dane matki (rasa/linia, opalitek) oraz link NFC.
- Przełączanie zakładek nie zapisuje danych ani nie wywołuje zapisu do Firestore/`localStorage`; stan aktywnej zakładki jest sesyjny i resetowany przy ponownym otwarciu karty tego samego ułika.
- Brak nowych pól modelu, nowych kolekcji/dokumentów/indeksów w Firestore oraz brak zmian w `firestore.rules`; zapis przez istniejące ścieżki (`UpdateUlikField` i powiązane).
- Etykiety PL/EN, dostępność (`aria-selected`, klawiatura, focus, cel ≥ 44 px), zawijanie na wąskich ekranach, tryb jasny i ciemny.

## Capabilities

### New Capabilities
- `ulik-weselny-detail-tabs`: karta ulika weselnego z paskiem zakładek „Widok główny" i „Ustawienia", stan sesyjny bez zapisu, analogiczny do karty ula towarowego.

### Modified Capabilities
- `collapsible-hive-settings`: dla `UlikDetailView` zwijana sekcja „Ustawienia" jest zastępowana przez zakładkę „Ustawienia" (po implementacji i zsynchronizowaniu delty).
- `ui-ux-mating-hive-detail`: opis widoku karta ułika weselnego uzupełniony o pasek zakładek i zasadę renderowania tylko aktywnej treści.

## Impact

- `frontend/src/Views/UlikDetail.elm`: pasek zakładek, stan `ulikDetailTab` w modelu, komunikat `SetUlikDetailTab`, renderowanie tylko aktywnej zakładki.
- `frontend/src/I18n/UlikDetail.elm`: nowe etykiety zakładek PL/EN.
- Brak zmian w `frontend/src/Types/Ulik.elm`, `frontend/src/Types/Core.elm` poza ewentualnym nowym typem zakładki i polem stanu sesyjnego; brak nowych portów JS i routingu.
- Brak zmian w `firestore.rules`, `firestore.indexes.json`, `functions/`.

## Decisions

1. **Liczba i kolejność zakładek (1A):** dokładnie dwie zakładki — „Widok główny" (domyślna) i „Ustawienia". Nie dodaje się zakładek funkcji z ula towarowego (Matka, Ramka pracy, Warroza, Ocena, Pyłek), ponieważ ulik weselny ma uproszczony model i użytkownik poprosił o „główny widok i ustawienia".
2. **Domyślna zakładka (2A):** „Widok główny"; po ponownym otwarciu karty ułika reset do „Widok głównego".
3. **Stan zakładki (3A):** wyłącznie sesyjny w `Model`, brak zapisu w Firestore ani `localStorage`, brak komunikatu o zapisie przy przełączaniu.
4. **Zakres ustawień (4A):** w zakładce „Ustawienia" znajdują się wszystkie dotychczasowe pola konfiguracyjne ułika (nazwa, typ, daty, matka/opalitek, NFC); podsumowanie operacyjne pozostaje w widoku głównym.
5. **Brak zmian danych (5A):** zmiana nie wymaga nowych pól modelu, kolekcji, indeksów ani modyfikacji `firestore.rules`.

## Out of Scope

- Komory ulików weselnych (zakres change `komory-ulikow-weselnych`).
- Nowe typy ulików weselnych i liczba komór (zakres `komory-ulikow-weselnych`).
- Dodatkowe zakładki funkcyjne dla ułika (matka, ramka pracy, warroza, ocena, pyłek).
