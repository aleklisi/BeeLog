# Spec Delta

## MODIFIED Requirements

### Requirement: Spójność przycisków zmiany stanów ulików weselnych z osią czasu
Przyciski zmiany stanów ulików weselnych — **(B)** Bezmatek, **(M)** Matecznik, **(N)** Matka nieunasienniona, **(PNU)** Potencjalnie nieunasienniona, **(UNC)** Matka unasienniona oraz **(PUNC)** Potencjalnie unasieniona czerwiąca — MUSZĄ odzwierciedlać kolory przypisane tym stanom na osi czasu.

Przyciski stanów MUST zachować zgodność kolorów z osią czasu.

#### Scenario: Dopasowanie koloru przycisku stanu do osi czasu
- **WHEN** użytkownik wyświetla przyciski zmiany stanu ulika weselnego obok lub w powiązaniu z osią czasu
- **THEN** kolorystyka każdego przycisku stanu (`(B)`, `(M)`, `(N)`, `(PNU)`, `(UNC)`, `(PUNC)`) odpowiada kolorowi danego stanu na osi czasu z zachowaniem czytelnego kontrastu tekstu w trybie jasnym i ciemnym

#### Scenario: Wizualne wyróżnienie aktualnie wybranego/aktywnego stanu
- **WHEN** ulik weselny ma przypisany konkretny stan (`(B)`, `(M)`, `(N)`, `(PNU)`, `(UNC)` lub `(PUNC)`) lub użytkownik wybiera dany stan
- **THEN** odpowiadający mu przycisk jest wizualnie wyróżniony (np. grubszym obramieniem, pierścieniem `ring` lub stanem aktywnym `aria-pressed`), podczas gdy inne stany pozostają czytelne i gotowe do wyboru