# Otwarte pytania i decyzje (akcje w ulu towarowym)

## Decyzje (potwierdzone)
1. Sekcja „Akcje” w karcie ula towarowego z pięcioma przyciskami: Odkład bez matki, Odkład z matką, Zsyaniec, Ścinanie mateczników, Miodobranie.
2. Popup z pytaniem o liczbę ramek tylko dla Odkład bez matki, Odkład z matką i Miodobranie; brak popupu dla Zsyaniec i Ścinanie mateczników.
3. Każda akcja zapisywana jako jedna nowa notatka w `hives/{hiveId}/notes` przez istniejący port `jsSaveNote`; brak nowej kolekcji Firestore.
4. Liczba ramek wymagana, liczba całkowita ≥ 1; nieprawidłowa wartość blokuje zapis i pokazuje komunikat.
5. Sekcja Akcje widoczna wyłącznie dla uli towarowych, nie dla ulików weselnych.
6. Notatka zaczyna się od znacznika `[BeeLog akcja ula]` z kluczami `[AKCJA]`, `[DATA]`, `[RAMEK]` (gdy dotyczy), `[AUTOR]`.
7. Nowa funkcja nie wymaga nowych uprawnień, reguł Firestore ani indeksów.

## Otwarte pytania (nieblokujące)
- Q1: Czy po zapisie akcji ma pojawić się osobny komunikat potwierdzenia poza notatką? (Właściciel: implementacja; Wpływ: UX; Nie blokuje.)
- Q2: Czy sekcja Akcje ma być renderowana wewnątrz istniejącej sekcji „Ustawienia” w HiveDetail, czy jako osobna sekcja obok niej? (Właściciel: implementacja; Wpływ: układ UI; Nie blokuje.)
- Q3: Czy liczba ramek powinna mieć górny limit (np. maksymalna liczba ramek w ulu)? (Właściciel: implementacja; Wpływ: walidacja; Nie blokuje.)

## Fakty AI-resolvable
- Sekcja Akcje w karcie ula towarowego: `frontend/src/Views/HiveDetail.elm`.
- Port zapisu notatki: `jsSaveNote` w `frontend/src/index.js`, obsługa `SubmitSaveNote` w `Main.elm`.
- Tłumaczenia: `frontend/src/I18n.elm`, rekord `Translations` oraz wersje PL/EN.
- Model ula i notatki: `frontend/src/Types/Core.elm`.
