# Proposal: Monitorowanie warrozy w uliach towarowych

> **Status: zastąpiona.** Ten zakres został uwspólniony ze zmianą [`varroa-monitoring-chart`](../varroa-monitoring-chart/proposal.md). Metody „Test pudrowy” i „Naturalny osyp” oraz ich obliczenia są częścią nowej zmiany, ale metoda jest przypisana do pasieki, a pomiar i wykres znajdują się w podwidoku pasieki. Nie implementować tej propozycji równolegle.

## Why
Pszczelarze korzystający z modułu uli towarowych w BeeLog nie mają sposobu na rejestrację wyników monitorowania obecności roztoczy warrozy (Varroa destructor) w poszczególnych uli. Dane te są kluczowe dla decyzji o leczeniu i ocenie kondycji rodzin. Wymagana jest możliwość włączenia monitorowania warrozy w ustawieniach pasieczysk towarowych, wyboru metody oraz zapisania wyniku pomiaru jako notatki dla danego ula.

## What Changes
- W sekcji „Pasieczyska towarowe” w Ustawieniach pojawi się tick „Włącz monitorowanie warrozy” oraz lista metod monitorowania warrozy (początkowo: test pudrowy, naturalny osyp).
- Po włączeniu monitorowania i wyborze metody, w karcie ula towarowego (sekcja Ustawienia) pojawi się nowa zakładka „Monitorowanie warrozy”, której wygląd zależy od wybranej metody.
- Dla metody test pudrowy: formularz z datą, liczbą pszczół (300 sztuk / 85 ml lub 400 sztuk / 100 ml), liczbą roztoczy oraz przyciskiem „Zapisz”, który doda notatkę z zapisana liczba roztoczy. Algorytm wylicza liczbę roztoczy na 100 pszczół, zaokrąglając zawsze w górę do liczby całkowitej, i zapisuje tę informację jako notatkę dla ula.
- Dla metody naturalny osyp: formularz z datą wsadzenia wkladki dennicowej, datą wyjęcia wkladki, liczba roztoczy naliczonych na wkladce oraz przyciskiem „Zapisz”, który zapisze te 3 informacje oraz policzy osyp dzienny (liczba roztoczy / liczba dni pomiaru) i zapisze te 4 informacje jako notatkę.

## Decisions
1. **Gdzie włączać:** ustawienia użytkownika, sekcja Pasieczyska towarowe (UserSettings), pola `enableVarroaMonitoring` (bool) oraz `varroaMonitoringMethod` (opcjonalny enum: TestPudrowy | NaturalnyOsyp).
2. **Gdzie pojawia się zakładka:** karta ula towarowego (HiveDetailView), w obrębie sekcji Ustawienia, widoczna tylko gdy monitorowanie jest włączone.
3. **Zapis wyniku:** wynik pomiaru zapisywany jest jako zwykła notatka (`Note`) dla danego ula za pomocą istniejącego portu `jsSaveNote`, bez nowej kolekcji w Firestore.
4. **Metody na start:** tylko test pudrowy i naturalny osyp; kolejne metody (np. test alkoholu, liczenie na kratek) mogą zostać dodane później jako rozszerzenie enuma.
5. **Zaokrąglanie:** dla testu pudrowego liczba roztoczy na 100 pszczół zawsze zaokrąglana w górę (ceiling) do liczby całkowitej.

## Capabilities

### New Capabilities
- `varroa-monitoring-commercial-hives`: monitorowanie warrozy w uliach towarowych z dwoma metodami pomiaru i zapisywaniem wyników jako notatek.

### Modified Capabilities
- Sekcja Pasieczyska towarowe w Ustawieniach (nowe pola w UserSettings).

## Impact
- Affected specs: `monitorowanie-warrozy`
- Affected code: `Types/Core.elm`, `Types/Decoders.elm`, `I18n.elm`, `frontend/src/index.js`, `Main.elm`, `Views/Settings.elm`, `Views/HiveDetail.elm`.
- Brak nowych kolekcji ani uprawnień w Firestore; dane zapisywane jako istniejące notatki ula.
- Testy: `make elm_test`, `make e2e_test`, `make test_openspec`.

## Pytania i odpowiedzi
- Czy zakładka ma być wspólna (jeden enum) czy osobna zakładka na metodę? → Jedna zakładka „Monitorowanie warrozy”, jej zawartość zależy od wybranej metody (prostsza implementacja, spójny interfejs).
- Czy zapis notatki ma nadpisać wcześniejszy wynik? → Nie, każdy pomiar to nowa notatka z timestampem, co pozwala śledzić historię.
