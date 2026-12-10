# Spec Delta: ui-ux-commercial-hive-list

## ADDED Requirements

### Requirement: Varroa subview switcher
Widok pasieki towarowej z dostępnym monitorowaniem warrozy SHALL pokazywać na górze przełącznik podwidoków „Ule” i „Monitorowanie warrozy”. Przełącznik SHALL używać spójnego z hodowlą matek wyglądu przycisków, SHALL być dostępny z klawiatury i SHALL mieć widoczny stan aktywny w trybie jasnym i ciemnym.

#### Scenario: Switcher on an eligible apiary
- **GIVEN** pasieka towarowa ma co najmniej jeden monitorowany ul, a globalne monitorowanie jest włączone
- **WHEN** użytkownik otworzy widok pasieki
- **THEN** nad listą uli widzi przyciski „Ule” i „Monitorowanie warrozy”
- **AND** aktywny podwidok jest wizualnie wyróżniony

#### Scenario: Keyboard navigation
- **WHEN** użytkownik porusza się po przełączniku klawiaturą
- **THEN** może przełączyć podwidok klawiszem Enter lub Space
- **AND** fokus jest widoczny w obu motywach

#### Scenario: Dark mode
- **GIVEN** włączony jest tryb ciemny
- **WHEN** użytkownik wyświetla przełącznik podwidoków
- **THEN** przyciski mają czytelny kontrast i wyraźny stan aktywny oraz fokus

### Requirement: Responsive varroa monitoring layout
Podwidok „Monitorowanie warrozy” SHALL mieścić panel dodawania pomiaru, wykres i legendę bez poziomego przepełnienia na telefonie oraz SHALL wykorzystywać dostępną szerokość na laptopie.

#### Scenario: Phone layout
- **WHEN** użytkownik otworzy podwidok monitorowania na ekranie 375px
- **THEN** panel pomiaru, wykres i legenda mieszczą się w szerokości ekranu
- **AND** poziomy pasek przewijania nie pojawia się
- **AND** elementy dotykowe mają co najmniej 44px wysokości

#### Scenario: Laptop layout
- **WHEN** użytkownik otworzy podwidok monitorowania na ekranie 1280px
- **THEN** wykres wykorzystuje szerokość treści, a legenda zawija się w czytelne wiersze
- **AND** panel pomiaru nie zasłania wykresu

#### Scenario: Legend on a narrow screen
- **WHEN** legenda zawiera wiele uli na wąskim ekranie
- **THEN** nazwy uli zawijają się bez ucinania
- **AND** każdy wpis pozostaje klikalny i czytelny
