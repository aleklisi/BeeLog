# Proposal

## Why

Użytkownicy chcą móc wpisywać lub wklejać kolorowe emotikony kółeczek (🔴🟠🟡🟢🔵🟣) w nazwach uli, aby łatwiej je wizualnie odróżniać na liście pasiek i w widokach szczegółowych. Obecnie nazwy uli są zwykłym tekstem bez wsparcia dla takich znaczników wizualnych.

## What Changes

- Dodanie wsparcia dla kolorowych emotikon kółeczek (🔴🟠🟡🟢🔵🟣) w polu nazwy uli (`name`) dla uli towarowych i weselnych
- Walidacja/oczyszczanie na froncie: zezwolenie na te konkretne emotikony na początku lub w dowolnym miejscu nazwy
- Zapis w Firestore bez zmian modelu — nazwa pozostaje zwykłym stringiem z osadzonymi znakami Unicode
- Brak zmian w `firestore.rules`, brak migracji danych, brak nowych pól ani kolekcji

## Capabilities

### New Capabilities

- `hive-name-emoji-colors`: Umożliwienie wklejania/wpisywania wybranych kolorowych emotikon kółeczek (🔴🟠🟡🟢🔵🟣) w nazwach uli we wszystkich widokach (lista pasiek, karta uła, szczegóły uła, modale tworzenia/edycji, zrzut stanu ula)

### Modified Capabilities

- `hives`: Rozszerzenie wymagań dotyczących nazwy uli o dopuszczenie wybranych emotikon Unicode w polu `name`

## Impact

- Kod frontendowy: formularze tworzenia/edycji uli, walidacja pola nazwy, wyświetlanie w listach i szczegółach
- Brak zmian w backendzie (Firebase Functions), modelu danych, `firestore.rules`, indeksach ani migracjach
- i18n: brak nowych kluczy tłumaczenia (emotikony są uniwersalne)