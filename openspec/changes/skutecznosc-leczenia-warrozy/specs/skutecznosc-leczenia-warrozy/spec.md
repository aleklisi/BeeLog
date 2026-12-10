# Spec: Skuteczność leczenia warrozy

## ADDED Requirements

### Requirement: Dwa pomiary warrozy (przed i po zabiegu)
Aplikacja SHALL umożliwiać rejestrację dwóch pomiarów liczby roztoczy warrozy w ulu: przed zabiegiem (pomiar 1) oraz po zabiegu (pomiar 2).

#### Scenario: Pomiar 1 przed zabiegiem
- **WHEN** użytkownik rejestruje pomiar przed zabiegiem
- **THEN** pomiar jest zapisywany jako notatka dla ula (pomiar 1)

#### Scenario: Pomiar 2 po zabiegu
- **WHEN** użytkownik rejestruje pomiar po przeprowadzeniu zabiegu
- **THEN** pomiar jest zapisywany jako notatka dla ula (pomiar 2)

### Requirement: Ocena skuteczności leczenia
Aplikacja SHALL na podstawie pomiaru 1 i pomiaru 2 oceniać skuteczność leczenia (redukcja liczby roztoczy w procentach).

#### Scenario: Wyliczenie skuteczności
- **WHEN** oba pomiary (przed i po) są zarejestrowane
- **THEN** aplikacja wylicza skuteczność leczenia jako procentową redukcję roztoczy i wyświetla ją użytkownikowi

### Requirement: Zabieg pomiędzy pomiarami
Pomiar 2 SHALL być rejestrowany dopiero po przeprowadzeniu zabiegu na warrozę.

#### Scenario: Brak pomiaru 1
- **WHEN** użytkownik próbuje zarejestrować pomiar 2 bez wcześniejszego pomiaru 1
- **THEN** aplikacja uniemożliwia zapis i informuje o konieczności uprzedniego pomiaru
