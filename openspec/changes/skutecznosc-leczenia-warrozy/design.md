# Design: Skuteczność leczenia warrozy

## Overview
Sekcja „Skuteczność leczenia” w zakładce „Monitorowanie warrozy” umożliwia zapisanie dwóch pomiarów warrozy (przed i po zabiegu) oraz wyliczenie skuteczności leczenia na ich podstawie.

## Flow
1. Użytkownik rejestruje pomiar 1 (przed zabiegiem) — zapisywany jako notatka.
2. Użytkownik przeprowadza zabieg na warrozę.
3. Użytkownik rejestruje pomiar 2 (po zabiegu) — zapisywany jako notatka.
4. Aplikacja wylicza skuteczność leczenia na podstawie różnicy pomiarów 1 i 2.

## Data
- Pomiar: metoda, data, liczba roztoczy (lub osyp dzienny), identyfikator ula.
- Skuteczność: ((pomiar1 - pomiar2) / pomiar1) * 100%, zaokrąglona do liczby całkowitej.
