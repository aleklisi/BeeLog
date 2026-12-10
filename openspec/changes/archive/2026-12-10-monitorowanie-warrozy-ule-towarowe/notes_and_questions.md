# Otwarte pytania i decyzje (monitorowanie warrozy w uliach towarowe)

## Decyzje (potwierdzone)
1. Monitorowanie włączane/wyłączane tickiem w sekcji Pasieczyska towarowe w Ustawieniach (`enableVarroaMonitoring`).
2. Metoda wybierana z listy: test pudrowy lub naturalny osyp (`varroaMonitoringMethod`).
3. Jedna zakładka „Monitorowanie warrozy” w karcie ula, zawartość zależy od metody (nie osobna zakładka na metodę).
4. Wynik zapisywany jako notatka `Note` dla ula przez istniejący port `jsSaveNote`; brak nowej kolekcji Firestore.
5. Roztocze na 100 pszczół (test pudrowy) zaokrąglane zawsze w górę (ceiling) do liczby całkowitej.
6. Osyp dzienny (naturalny osyp) = liczba roztoczy / liczba dni pomiaru.
7. Nowe pola mają wartości domyślne (`False`, `Nothing`) – brak migracji dla istniejących użytkowników.

## Otwarte pytania (nieblokujące)
- Q1: Czy po zapisie wyniku ma pojawić się osobny komunikat potwierdzenia poza zapisaną notatką? (Właściciel: implementacja; Wpływ: UX; Nie blokuje.)
- Q2: Czy zakładka ma być renderowana wewnątrz istniejącej sekcji „Ustawienia” w HiveDetail, czy jako osobna sekcja collapsible obok niej? (Właściciel: implementacja; Wpływ: układ UI; Nie blokuje.)

## Fakty AI-resolvable
- Sekcja Pasieczyska towarowe w Ustawieniach: `frontend/src/Views/Settings.elm`, linie ~225-259.
- Port zapisu notatki: `jsSaveNote` w `frontend/src/index.js`, obsługa `SubmitSaveNote` w `Main.elm` (~4303).
- Dekodowanie UserSettings: `frontend/src/Types/Decoders.elm`, `decodeUserSettings` (linia 219).
- Tłumaczenia: `frontend/src/I18n.elm`, rekord `Translations` oraz wersje PL/EN.
