# Design

## Context
Zobacz `proposal.md` za motywacją i zakresem. Aplikacja BeeLog to PWA w Elm MVU z Firebase Auth i Cloud Firestore. Ustawienia użytkownika (`UserSettings`) są przechowywane w dokumencie `users/{uid}` w Firestore i synchronizowane przez porty Elm ↔ JS (`index.js`). Notatki ula (`Note`) są już obsługiwane przez port `jsSaveNote` i wyświetlane w karcie ula (`HiveDetailView`).

## Goals / Non-Goals

**Goals:**
- Włączenie/wyłączenie monitorowania warrozy w ustawieniach pasieczysk towarowych.
- Wybór metody monitorowania z listy (test pudrowy, naturalny osyp).
- Nowa zakładka „Monitorowanie warrozy” w karcie ula towarowego, z formularzem dostosowanym do metody.
- Obliczenie i zapis wyniku jako notatka ula (test pudrowy: roztocze na 100 pszczół zaokrąglone w górę; naturalny osyp: osyp dzienny).
- Brak zmian w modelu uprawnień ani nowych kolekcji Firestore.

**Non-Goals:**
- Panel zarządzania metodami (hard-coded lista na start).
- Nowa kolekcja/wyniki warrozy osobne od notatek.
- Wykresy, alerty progu económico ani automatyczne rekomendacje leczenia.
- Inne metody niż test pudrowy i naturalny osyp w tym etapie.

## Decisions

- `VarroaMethod = TestPudrowy | NaturalnyOsyp` dodany do `Types/Core.elm`; pola `enableVarroaMonitoring : Bool` i `varroaMonitoringMethod : Maybe VarroaMethod` w `UserSettings` oraz `Model`.
- Port `jsSaveUserSettings` i `index.js` obsługują nowe pola (zapis merge, domyślne wartości: wyłączone, brak metody).
- Zakładka renderowana w `HiveDetailView` w sekcji Ustawienia, widoczna tylko gdy `enableVarroaMonitoring == True`; zawartość zależy od `varroaMonitoringMethod`.
- Formularz testu pudrowego: data (date input), liczba pszczół (select: 300/85ml lub 400/100ml), liczba roztoczy (number), przycisk Zapisz. Wynik: `ceiling(roztocze * 100 / pszczoly)` zapisany w notatce.
- Formularz naturalnego osypu: data wsadzenia wkladki, data wyjęcia wkladki, liczba roztoczy na wkladce, przycisk Zapisz. Wynik: 3 dane wejściowe + `osyp dzienny = roztocze / liczba dni` zapisane w notatce.
- Zapis przez istniejący port `jsSaveNote` (komunikat `SaveVarroaMonitoring`), bez duplikowania logiki zapisu notatki.
- Tekst notatki zawiera metodę, daty, dane wejściowe i obliczony wynik, aby był czytelny w liście notatek.

## Risks / Trade-offs

- **Brak walidacji daty wyjęcia przed wsadzeniem** → forma powinna blokować zapis, jeśli data wyjęcia wcześniejsza niż wsadzenia (naturalny osyp).
- **Dzielenie przez zero** (osyp dzienny przy 0 dniach) → chronione walidacją (co najmniej 1 dzień).
- **Brak metody po włączeniu ticka** → zakładka niewidoczna / pusta do momentu wyboru metody; komunikat zachęcający do wyboru.
- **Język interfejsu** – wszystkie nowe napisy dodane do `I18n.elm` (PL i EN) z `t.localize` dla wartości enum.

## Migration Plan
Nie wymaga migracji danych; nowe pola mają domyślne wartości (`False`, `Nothing`) dla istniejących użytkowników.
