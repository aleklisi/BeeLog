# ui-ux-public-profile

## Purpose

Publiczny profil pszczelarza (`PublicProfile.elm` — profil pod własnym slugiem) — podgląd publiczny profilu (nazwa, opis markdown, adres, telefon, mapa lokalizacji), edycja pól, walidacja slugu (3–40 znaków), podgląd podglądu, publikacja, zdjęcie profilowe, kopiowanie linku i usuwanie profilu.

## Stan obecny (analiza)

- Formularz edycji profilu w ustawieniach: pola slug, nazwa, opis (textarea 6 wierszy, limit 2000 znaków z licznikiem), adres, telefon, zdjęcie (plik + podgląd `size-20`), opublikowane (checkbox), przyciski Zapisz/Kopiuj link/Podgląd/Usuń profil.
- Walidacja slugu z potwierdzeniem zmiany (alertdialog) i komunikatami błędów.
- Podgląd publiczny: nazwa, opis wyrenderowany markdown, mapa (jeśli adres zgeokodowany).
- Pola input mają `width: 100%` — dobrze na telefonie, na laptopie zbyt szerokie.
- Przyciski akcji profilu (Zapisz, Kopiuj link, Podgląd, Usuń) w jednym wierszu `flex-wrap gap-2` — na wąskim ekranie zawijają się, co jest poprawne.
- Podgląd profilu publicznego jako podgląd w ustawieniach — na telefonie może być wąski.

## Możliwości poprawy UI/UX

### Telefon
- Pola profilu jeden pod drugim na pełnej szerokości.
- Licznik znaków opisu widoczny pod textarea.
- Przyciski akcji w jednym wierszu z zawijaniem, każdy ≥ 44px lub na pełną szerokość na bardzo wąskich ekranach.
- Podgląd publiczny jako karta pod formularzem.

### Laptop
- Formularz edycji z ograniczonym marginesem czytania, pola mogą być obok siebie (slug i nazwa).
- Podgląd publiczny obok formularza lub jako wyraźna karta na pełną szerokość kontenera.

## Requirements

### Requirement: Formularz profilu publicznego responsywny
Pola profilu (slug, nazwa, opis, adres, telefon, zdjęcie) MUST mieścić się na wąskim ekranie i nie być niepotrzebnie rozciągnięte na laptopie.

#### Scenario: Edycja profilu na telefonie
- **WHEN** użytkownik edytuje profil publiczny na ekranie 375px
- **THEN** wszystkie pola są widoczne jeden pod drugim na pełnej szerokości
- **AND** walidacja slugu i komunikaty błędu są czytelne pod polami

#### Scenario: Edycja profilu na laptopie
- **WHEN** użytkownik edytuje profil na ekranie 1280px
- **THEN** formularz zachowuje ograniczoną szerokość czytania

### Requirement: Akcje profilu wygodne w dotyku
Przyciski Zapisz, Kopiuj link, Podgląd i Usuń profil MUST mieć cel dotykowy co najmniej 44px na telefonie; przycisk usuwania jest czerwony i odróżnialny.

#### Scenario: Kopiowanie linku profilu na telefonie
- **WHEN** użytkownik dotyka przycisku kopiowania linku profilu na ekranie 375px
- **THEN** link do profilu jest kopiowany do schowka
- **AND** przycisk ma co najmniej 44px wysokości
