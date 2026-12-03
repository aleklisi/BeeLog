# app-branding Specification

## Purpose

Definiuje tożsamość wizualną aplikacji BeeLog w przeglądarce: ikonę strony (favicon) opartą na emoji pszczoły, jej zachowanie oraz dostępność w środowisku developerskim i produkcyjnym.

## Requirements

### Requirement: Ikona strony z emoji pszczoły
Dokument HTML aplikacji MUST deklarować ikonę strony (favicon) przedstawiającą pszczołę 🐝. Przeglądarka MUST wyświetlać tę ikonę w karcie, zakładkach i historii zamiast domyślnej ikony przeglądarki. Ikona MUST być osadzona w dokumencie i MUST renderować się bez pobierania zewnętrznych zasobów sieciowych.

#### Scenario: Ikona pszczoły w karcie przeglądarki
- **WHEN** użytkownik otwiera aplikację BeeLog w przeglądarce
- **THEN** karta przeglądarki wyświetla ikonę pszczoły 🐝 zamiast domyślnej ikony przeglądarki

#### Scenario: Ikona działa bez dostępu do sieci
- **WHEN** aplikacja jest otwarta, a zewnętrzne zasoby sieciowe są niedostępne
- **THEN** ikona pszczoły nadal jest wyświetlana w karcie przeglądarki

### Requirement: Ikona dostępna w środowisku developerskim i produkcyjnym
Ta sama ikona pszczoły MUST być dostępna zarówno podczas lokalnego uruchomienia aplikacji przez serwer developerski, jak i w zbudowanej aplikacji wdrożonej na Firebase Hosting. Proces budowania MUST zachować deklarację ikony w wynikowym dokumencie HTML.

#### Scenario: Ikona podczas lokalnego developmentu
- **WHEN** deweloper uruchamia aplikację lokalnie serwerem developerskim i otwiera ją w przeglądarce
- **THEN** dokument zawiera deklarację ikony pszczoły i przeglądarka wyświetla ją w karcie

#### Scenario: Ikona w zbudowanej aplikacji
- **WHEN** aplikacja zostaje zbudowana i otwarta z katalogu wynikowego lub z Firebase Hosting
- **THEN** wynikowy dokument HTML nadal zawiera deklarację ikony pszczoły i przeglądarka wyświetla ją w karcie
